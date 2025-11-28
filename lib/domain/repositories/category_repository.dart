import '../entities/category.dart';
import '../entities/transaction.dart';

abstract class CategoryRepository {
  Future<List<Category>> getAllCategories();
  Future<List<Category>> getCategoriesByType(TransactionType type);
  Future<Category?> getCategoryById(String id);
  Future<void> addCategory(Category category);
  Future<void> updateCategory(Category category);
  Future<void> deleteCategory(String id);
  Future<void> reorderCategories(List<Category> categories);
  Stream<List<Category>> watchCategories();
}
