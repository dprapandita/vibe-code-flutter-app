import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:journal_app/core/database/database_service.dart';
import 'package:journal_app/core/database/diary_model.dart';
import 'package:isar_community/isar.dart';

class DiaryRepository {
  final Isar _db;

  DiaryRepository(this._db);

  Future<int> saveDiary(Diary diary) async {
    return _db.writeTxn(() async {
      return await _db.diarys.put(diary);
    });
  }

  Future<bool> deleteDiary(int id) async {
    return _db.writeTxn(() async {
      return await _db.diarys.delete(id);
    });
  }

  Future<Diary?> getDiary(int id) async {
    return await _db.diarys.get(id);
  }

  Future<List<Diary>> getAllDiaries() async {
    return await _db.diarys.where().sortByCreatedAtDesc().findAll();
  }

  Future<List<Diary>> searchDiaries(String keyword) async {
    return await _db.diarys
        .filter()
        .titleContains(keyword, caseSensitive: false)
        .sortByCreatedAtDesc()
        .findAll();
  }

  Stream<List<Diary>> watchAllDiaries() {
    return _db.diarys.where().sortByUpdatedAtDesc().watch(
      fireImmediately: true,
    );
  }
}

final diaryRepositoryProvider = Provider<DiaryRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return DiaryRepository(dbService.db);
});

final diariesProvider = StreamProvider<List<Diary>>((ref) {
  final repo = ref.watch(diaryRepositoryProvider);
  return repo.watchAllDiaries();
});
