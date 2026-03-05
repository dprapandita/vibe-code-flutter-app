import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_service.dart';
import '../../../../core/database/spiritual_reading_model.dart';
import 'package:isar_community/isar.dart';

class SpiritualSeeder {
  final Isar _isar;

  SpiritualSeeder(this._isar);

  /// Membaca JSON dan menyimpan datanya ke Isar jika tabel masih kosong.
  /// Dipanggil sekali saat aplikasi pertama kali dijalankan (cold start).
  Future<void> seedInitialData() async {
    final count = await _isar.spiritualReadings.count();

    // Jika database sudah ada isinya, tidak perlu seeding lagi
    if (count > 0) return;

    try {
      // Baca file JSON dari assets
      final jsonString = await rootBundle.loadString(
        'assets/data/spiritual_readings.json',
      );
      final List<dynamic> jsonList = jsonDecode(jsonString);

      // Konversi ke model Isar
      final readings = jsonList.map((json) {
        return SpiritualReading()
          ..religion = json['religion'] as String
          ..category = json['category'] as String
          ..title = json['title'] as String
          ..body = json['body'] as String
          ..reference = json['reference'] as String?
          ..isBookmarked = false;
      }).toList();

      // Batch insert ke database
      await _isar.writeTxn(() async {
        await _isar.spiritualReadings.putAll(readings);
      });

      if (kDebugMode) {
        print(
        'SpiritualSeeder: Berhasil memasukkan ${readings.length} data awal.',
      );
      }
    } catch (e) {
      if (kDebugMode) {
        print('SpiritualSeeder Error: Gagal membaca/menyimpan data JSON - $e');
      }
    }
  }
}

// Provider untuk seeder
final spiritualSeederProvider = Provider<SpiritualSeeder>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return SpiritualSeeder(dbService.db);
});
