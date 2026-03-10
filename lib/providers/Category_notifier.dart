// import 'package:riverpod_annotation/riverpod_annotation.dart';
// import '../Models/Category.dart';
// import '../DAO/CategoryDAO.dart';
//
// part 'Category_notifier.g.dart';
//
// @Riverpod(keepAlive: true)
// class CategoryNotifier extends _$CategoryNotifier {
//   final CategoryDAO _categoryDAO = CategoryDAO();
//
//   @override
//   Future<List<Category>> build() async {
//     // Mac dinh lay tat ca, sau nay co the loc theo accountId neu can
//     return await _categoryDAO.getAllCategories();
//   }
//
//   Future<void> addCategory(Category category) async {
//     await _categoryDAO.insertCategory(category);
//     ref.invalidateSelf();
//     await future;
//   }
//
//   Future<void> editCategory(Category category) async {
//     await _categoryDAO.updateCategory(category);
//     ref.invalidateSelf();
//     await future;
//   }
//
//   Future<void> deleteCategory(int id) async {
//     await _categoryDAO.deleteCategory(id);
//     ref.invalidateSelf();
//     await future;
//   }
// }
