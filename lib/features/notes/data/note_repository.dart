import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:journal_app/core/database/database_service.dart';
import 'package:journal_app/core/database/note_model.dart';
import 'package:isar_community/isar.dart';

class NoteRepository {
  final Isar _db;

  NoteRepository(this._db);

  Future<int> saveNote(Note note) async {
    return _db.writeTxn(() async {
      return await _db.notes.put(note);
    });
  }

  Future<bool> deleteNote(int id) async {
    return _db.writeTxn(() async {
      return await _db.notes.delete(id);
    });
  }

  Future<Note?> getNote(int id) async {
    return await _db.notes.get(id);
  }

  Future<List<Note>> getAllNotes() async {
    return await _db.notes.where().sortByCreatedAtDesc().findAll();
  }

  Future<List<Note>> searchNotes(String keyword) async {
    return await _db.notes
        .filter()
        .titleContains(keyword, caseSensitive: false)
        .sortByCreatedAtDesc()
        .findAll();
  }

  Stream<List<Note>> watchAllNotes() {
    return _db.notes.where().sortByUpdatedAtDesc().watch(fireImmediately: true);
  }
}

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return NoteRepository(dbService.db);
});

final notesProvider = StreamProvider<List<Note>>((ref) {
  final repo = ref.watch(noteRepositoryProvider);
  return repo.watchAllNotes();
});
