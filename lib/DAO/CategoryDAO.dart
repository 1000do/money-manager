import 'package:sqflite/sqflite.dart';
import '../Database/DatabaseHelper.dart';
import '../Models/Category.dart';

class CategoryDAO {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertCategory(Category category) async {
    final db = await _dbHelper.database;
    return await db.insert('categories', category.toJson());
  }

  Future<List<Category>> getAllCategories() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return List.generate(maps.length, (i) => Category.fromJson(maps[i]));
  }

  Future<int> deleteCategory(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('categories', where: 'category_id = ?', whereArgs: [id]);
  }
}
