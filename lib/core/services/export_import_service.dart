import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
// import 'package:path_provider/path_provider.dart';
import 'package:journal_app/core/database/diary_model.dart';
import 'package:journal_app/core/database/note_model.dart';
import 'package:journal_app/features/diary/data/diary_repository.dart';
import 'package:journal_app/features/notes/data/note_repository.dart';

class ExportImportService {
  final DiaryRepository _diaryRepo;
  final NoteRepository _noteRepo;

  ExportImportService(this._diaryRepo, this._noteRepo);

  /// Exports all notes and diaries to a selected local directory.
  Future<String?> exportData() async {
    try {
      final diaries = await _diaryRepo.getAllDiaries();
      final notes = await _noteRepo.getAllNotes();

      final data = {
        'version': 1,
        'diaries': diaries
            .map(
              (d) => {
                'title': d.title,
                'content': d.content,
                'mood': d.mood,
                'tags': d.tags,
                'createdAt': d.createdAt.toIso8601String(),
                'updatedAt': d.updatedAt.toIso8601String(),
                'isFavorite': d.isFavorite,
                'isLocked': d.isLocked,
              },
            )
            .toList(),
        'notes': notes
            .map(
              (n) => {
                'title': n.title,
                'content': n.content,
                'tags': n.tags,
                'createdAt': n.createdAt.toIso8601String(),
                'updatedAt': n.updatedAt.toIso8601String(),
                'isFavorite': n.isFavorite,
              },
            )
            .toList(),
      };

      final jsonString = jsonEncode(data);

      String? directoryPath = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Select folder to save export file',
      );

      if (directoryPath == null) {
        return null; // User canceled
      }

      final fileName =
          'journal_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('$directoryPath/$fileName');

      await file.writeAsString(jsonString);
      return file.path;
    } catch (e) {
      throw Exception('Failed to export data: $e');
    }
  }

  /// Imports notes and diaries from a selected JSON file.
  Future<int> importData() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        return 0; // User canceled
      }

      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      if (data['version'] != 1) {
        throw Exception('Unsupported backup version');
      }

      int importedCount = 0;

      if (data['diaries'] != null) {
        final diariesList = data['diaries'] as List;
        for (var item in diariesList) {
          final diary = Diary()
            ..title = item['title']
            ..content = item['content']
            ..mood = item['mood']
            ..tags = (item['tags'] as List?)?.cast<String>() ?? []
            ..createdAt = DateTime.parse(item['createdAt'])
            ..updatedAt = DateTime.parse(item['updatedAt'])
            ..isFavorite = item['isFavorite'] ?? false
            ..isLocked = item['isLocked'] ?? false;
          await _diaryRepo.saveDiary(diary);
          importedCount++;
        }
      }

      if (data['notes'] != null) {
        final notesList = data['notes'] as List;
        for (var item in notesList) {
          final note = Note()
            ..title = item['title']
            ..content = item['content']
            ..tags = (item['tags'] as List?)?.cast<String>() ?? []
            ..createdAt = DateTime.parse(item['createdAt'])
            ..updatedAt = DateTime.parse(item['updatedAt'])
            ..isFavorite = item['isFavorite'] ?? false;
          await _noteRepo.saveNote(note);
          importedCount++;
        }
      }

      return importedCount;
    } catch (e) {
      throw Exception('Failed to import data: $e');
    }
  }
}

final exportImportServiceProvider = Provider<ExportImportService>((ref) {
  return ExportImportService(
    ref.read(diaryRepositoryProvider),
    ref.read(noteRepositoryProvider),
  );
});
