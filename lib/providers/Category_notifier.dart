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
    // Lắng nghe accountProvider để lấy ID người dùng hiện tại
    final account = ref.watch(accountProvider).value;
    
    // Nếu có người dùng đăng nhập, lấy danh mục của người đó
    if (account != null && account.accountId != null) {
      return await _categoryDAO.getCategoriesByAccountId(account.accountId!);
    }
    
    // Nếu chưa đăng nhập, trả về danh sách rỗng
    return [];
  }

  Future<void> addCategory(String name, {int? iconCode}) async {
    final account = ref.read(accountProvider).value;
    if (account == null || account.accountId == null) return;

    final category = Category(categoryName: name, categoryIcon: iconCode);
    final categoryId = await _categoryDAO.insertCategory(category);
    
    // Liên kết category mới với account hiện tại trong bảng trung gian account_categories
    await _categoryDAO.insertAccountCategory(account.accountId!, categoryId);
    
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteCategory(int id) async {
    await _categoryDAO.deleteCategory(id);
    ref.invalidateSelf();
    await future;
  }
}
