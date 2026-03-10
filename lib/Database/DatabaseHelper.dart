import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const _databaseName = 'expense_management.db';
  // Nâng version lên 3 để thêm bảng trung gian account_categories
  static const _databaseVersion = 3;

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabases();
    return _database!;
  }

  Future<Database> _initDatabases() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < newVersion) {
          // Xóa và tạo lại để đảm bảo cấu trúc sạch (Lưu ý: sẽ mất dữ liệu cũ)
          await db.execute('DROP TABLE IF EXISTS account_categories');
          await db.execute('DROP TABLE IF EXISTS transactions');
          await db.execute('DROP TABLE IF EXISTS categories');
          await db.execute('DROP TABLE IF EXISTS accounts');
          await _onCreate(db, newVersion);
        }
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Bảng ACCOUNT
    await db.execute('''
    CREATE TABLE accounts(
      account_id INTEGER PRIMARY KEY AUTOINCREMENT,
      phone TEXT NOT NULL UNIQUE,
      password TEXT NOT NULL,
      name TEXT,
      created_date TEXT,
      status INTEGER DEFAULT 1
    )
    ''');

    // 2. Bảng CATEGORY (Chứa thông tin gốc của danh mục)
    await db.execute('''
    CREATE TABLE categories(
      category_id INTEGER PRIMARY KEY AUTOINCREMENT,
      category_name TEXT NOT NULL,
      category_icon INTEGER
    )
    ''');

    // 3. Bảng trung gian ACCOUNT_CATEGORIES (Quan hệ Nhiều - Nhiều)
    await db.execute('''
    CREATE TABLE account_categories(
      account_id INTEGER NOT NULL,
      category_id INTEGER NOT NULL,
      PRIMARY KEY (account_id, category_id),
      FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE CASCADE,
      FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
    )
    ''');

    // Chèn danh mục mặc định vào bảng categories
    final List<Map<String, dynamic>> defaultCategories = [
      {'category_name': 'Ăn uống', 'category_icon': Icons.restaurant.codePoint},
      {'category_name': 'Chi tiêu', 'category_icon': Icons.local_mall.codePoint},
      {'category_name': 'Quần áo', 'category_icon': Icons.checkroom.codePoint},
      {'category_name': 'Mỹ phẩm', 'category_icon': Icons.face_retouching_natural.codePoint},
      {'category_name': 'Phí gia', 'category_icon': Icons.home.codePoint},
      {'category_name': 'Y tế', 'category_icon': Icons.medical_services.codePoint},
    ];

    for (var cat in defaultCategories) {
      await db.insert('categories', cat);
    }

    // 4. Bảng TRANSACTIONS
    await db.execute('''
    CREATE TABLE transactions(
      transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
      account_id INTEGER NOT NULL,
      category_id INTEGER NOT NULL,
      transaction_type TEXT NOT NULL CHECK(transaction_type IN ('income','expense')),
      amount REAL NOT NULL,
      note TEXT,
      transaction_date TEXT,
      FOREIGN KEY(account_id) REFERENCES accounts(account_id),
      FOREIGN KEY(category_id) REFERENCES categories(category_id)
    )
    ''');
  }
}
