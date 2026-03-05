import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:journal_app/core/database/database_service.dart';
import 'package:journal_app/core/database/spiritual_reading_model.dart';
import 'package:isar_community/isar.dart';

class SpiritualRepository {
  final Isar _db;

  SpiritualRepository(this._db);

  Future<int> saveSpiritualReading(SpiritualReading reading) async {
    return _db.writeTxn(() async {
      return await _db.spiritualReadings.put(reading);
    });
  }

  Future<List<SpiritualReading>> getSpiritualReadings() async {
    return await _db.spiritualReadings.where().findAll();
  }

  Future<List<SpiritualReading>> getSpiritualReadingsByReligion(
    String religion,
  ) async {
    return await _db.spiritualReadings
        .filter()
        .religionEqualTo(religion)
        .findAll();
  }
}

final spiritualRepositoryProvider = Provider<SpiritualRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return SpiritualRepository(dbService.db);
});
