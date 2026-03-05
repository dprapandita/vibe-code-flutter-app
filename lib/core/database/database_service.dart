import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'note_model.dart';
import 'diary_model.dart';
import 'spiritual_reading_model.dart';
import 'user_category_model.dart';

class DatabaseService {
  final Isar _isar;

  DatabaseService(this._isar);

  static Future<DatabaseService> init() async {
    final dir = await getApplicationDocumentsDirectory();
    final isar = await Isar.open([
      NoteSchema,
      DiarySchema,
      SpiritualReadingSchema,
      UserCategorySchema,
    ], directory: dir.path);
    return DatabaseService(isar);
  }

  Isar get db => _isar;
}

// Global Provider for the low-level database connection
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  throw UnimplementedError(
    'databaseServiceProvider must be overridden in main.dart',
  );
});
