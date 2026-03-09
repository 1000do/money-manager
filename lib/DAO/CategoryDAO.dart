import 'package:sqflite/sqflite.dart';
import '../Database/DatabaseHelper.dart';
import '../Models/Category.dart';

class CategoryDAO {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Insert a category
  Future<int> insertCategory(Category category) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'categories',
      category.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get categories for a specific account
  Future<List<Category>> getCategoriesByAccount(int accountId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'account_id = ?',
      whereArgs: [accountId],
    );

    return List.generate(maps.length, (i) {
      return Category.fromJson(maps[i]);
    });
  }

  // Get all categories (optional, usually you want by account)
  Future<List<Category>> getAllCategories() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('categories');

    return List.generate(maps.length, (i) {
      return Category.fromJson(maps[i]);
    });
  }

  // Update a category
  Future<int> updateCategory(Category category) async {
    final db = await _dbHelper.database;
    return await db.update(
      'categories',
      category.toJson(),
      where: 'category_id = ?',
      whereArgs: [category.categoryId],
    );
  }

  // Delete a category
  Future<int> deleteCategory(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'categories',
      where: 'category_id = ?',
      whereArgs: [id],
    );
  }
}
