import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../Models/Category.dart';
import '../DAO/CategoryDAO.dart';
import 'account_notifier.dart';

part 'Category_notifier.g.dart';

@Riverpod(keepAlive: true)
class CategoryNotifier extends _$CategoryNotifier {
  final CategoryDAO _categoryDAO = CategoryDAO();

  @override
  Future<List<Category>> build() async {
    // Tạm thời fix cứng accountId là 1
    const int currentAccountId = 1;
    
    // Chỉ lấy category của account này
    return await _categoryDAO.getCategoriesByAccountId(currentAccountId);
  }

  Future<void> addCategory(String name, {int? iconCode}) async {
    // Tạm thời fix cứng accountId là 1
    const int currentAccountId = 1;

    final category = Category(categoryName: name, categoryIcon: iconCode);
    final categoryId = await _categoryDAO.insertCategory(category);
    
    // Liên kết category mới với account hiện tại trong bảng trung gian account_categories
    await _categoryDAO.insertAccountCategory(currentAccountId, categoryId);
    
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteCategory(int id) async {
    await _categoryDAO.deleteCategory(id);
    ref.invalidateSelf();
    await future;
  }
}
