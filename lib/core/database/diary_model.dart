import 'package:isar_community/isar.dart';

part 'diary_model.g.dart';

@collection
class Diary {
  Id id = Isar.autoIncrement;

  @Index(caseSensitive: false)
  String? title;

  String? content;

  String? mood;

  List<String>? tags;

  @Index()
  late DateTime createdAt;

  @Index()
  late DateTime updatedAt;

  bool isFavorite = false;
  bool isLocked = false;
}
