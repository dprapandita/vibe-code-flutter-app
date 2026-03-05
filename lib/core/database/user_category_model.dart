import 'package:isar_community/isar.dart';

part 'user_category_model.g.dart';

@collection
class UserCategory {
  Id id = Isar.autoIncrement;

  @Index(unique: true, caseSensitive: false)
  late String name;
}
