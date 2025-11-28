import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/realm_database.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final RealmDatabase _database;

  CategoryRepositoryImpl(this._database);

  @override
  Future<List<Category>> getAllCategories() async {
    final results = _database.query<CategoryModel>(
      'TRUEPREDICATE SORT(order ASC)',
    );
    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<Category>> getCategoriesByType(TransactionType type) async {
    final results = _database.query<CategoryModel>(
      'type == \$0 SORT(order ASC)',
      [type.name],
    );
    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    final model = _database.findById<CategoryModel>(id);
    return model?.toEntity();
  }

  @override
  Future<void> addCategory(Category category) async {
    _database.add(category.toModel());
  }

  @override
  Future<void> updateCategory(Category category) async {
    _database.update(category.toModel());
  }

  @override
  Future<void> deleteCategory(String id) async {
    _database.deleteById<CategoryModel>(id);
  }

  @override
  Future<void> reorderCategories(List<Category> categories) async {
    for (int i = 0; i < categories.length; i++) {
      final updated = categories[i].copyWith(order: i);
      _database.update(updated.toModel());
    }
  }

  @override
  Stream<List<Category>> watchCategories() {
    return _database.findAll<CategoryModel>().changes.map(
      (changes) => changes.results.map((e) => e.toEntity()).toList(),
    );
  }
}
