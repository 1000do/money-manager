import 'package:sqflite/sqflite.dart';
import '../Database/DatabaseHelper.dart';
import '../Models/Category.dart';

class CategoryDAO {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertCategory(Category category) async {
    final db = await _dbHelper.database;
    return await db.insert('categories', category.toJson());
  }

  // Thêm liên kết giữa Account và Category
  Future<void> insertAccountCategory(int accountId, int categoryId) async {
    final db = await _dbHelper.database;
    await db.insert('account_categories', {
      'account_id': accountId,
      'category_id': categoryId,
    });
  }

  Future<List<Category>> getAllCategories() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return List.generate(maps.length, (i) => Category.fromJson(maps[i]));
  }

  // Lấy danh mục riêng của từng tài khoản
  Future<List<Category>> getCategoriesByAccountId(int accountId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT c.* FROM categories c
      JOIN account_categories ac ON c.category_id = ac.category_id
      WHERE ac.account_id = ?
    ''', [accountId]);
    return List.generate(maps.length, (i) => Category.fromJson(maps[i]));
  }

  Future<int> deleteCategory(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('categories', where: 'category_id = ?', whereArgs: [id]);
  }
}
