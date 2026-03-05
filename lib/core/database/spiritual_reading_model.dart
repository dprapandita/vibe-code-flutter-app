import 'package:isar_community/isar.dart';

part 'spiritual_reading_model.g.dart';

/// MODUL: BACAAN 5 AGAMA
@collection
class SpiritualReading {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String religion; // 'Islam', 'Kristen', 'Katolik', 'Hindu', 'Buddha'

  @Index()
  late String category; // 'Kitab Suci', 'Doa Harian', 'Renungan'

  @Index(caseSensitive: false)
  late String title;

  late String body;

  bool isBookmarked = false;

  // Metadata tambahan jika butuh rujukan ayat/bab
  String? reference;
}
