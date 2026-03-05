import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:journal_app/core/database/database_service.dart';
import 'package:journal_app/core/database/user_category_model.dart';
import 'package:isar_community/isar.dart';

class UserCategoryRepository {
  final Isar _db;

  UserCategoryRepository(this._db);

  Future<int> saveCategory(UserCategory category) async {
    return _db.writeTxn(() async {
      return await _db.userCategorys.put(category);
    });
  }

  Future<bool> deleteCategory(int id) async {
    return _db.writeTxn(() async {
      return await _db.userCategorys.delete(id);
    });
  }

  Future<List<UserCategory>> getAllCategories() async {
    return await _db.userCategorys.where().findAll();
  }

  Stream<List<UserCategory>> watchAllCategories() {
    return _db.userCategorys.where().watch(fireImmediately: true);
  }
}

final userCategoryRepositoryProvider = Provider<UserCategoryRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return UserCategoryRepository(dbService.db);
});

final userCategoriesProvider = StreamProvider<List<UserCategory>>((ref) {
  final repo = ref.watch(userCategoryRepositoryProvider);
  return repo.watchAllCategories();
});
