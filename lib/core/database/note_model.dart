import 'package:isar_community/isar.dart';

part 'note_model.g.dart';

@collection
class Note {
  Id id = Isar.autoIncrement;

  @Index(caseSensitive: false)
  String? title;

  String? content;

  List<String>? tags;

  String? category;

  int priority = 0; // 0 = Biasa, 1 = Penting, 2 = Urgent

  DateTime? reminder;

  String? link;

  @Index()
  late DateTime createdAt;

  @Index()
  late DateTime updatedAt;

  bool isFavorite = false;
}
