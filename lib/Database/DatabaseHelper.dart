import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const _databaseName = 'expense_management.db';
  // Tăng version lên 2 để cập nhật lại bảng và dữ liệu set cứng
  static const _databaseVersion = 2;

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
    
    // Xóa database cũ nếu bạn muốn làm lại hoàn toàn từ đầu (Optional)
    // await deleteDatabase(path); 

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        // Xử lý khi tăng version
        if (oldVersion < newVersion) {
          await db.execute('DROP TABLE IF EXISTS categories');
          await db.execute('DROP TABLE IF EXISTS accounts');
          await db.execute('DROP TABLE IF EXISTS transactions');
          await _onCreate(db, newVersion);
        }
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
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

    await db.execute('''
    CREATE TABLE categories(
      category_id INTEGER PRIMARY KEY AUTOINCREMENT,
      category_name TEXT NOT NULL,
      category_icon INTEGER
    )
    ''');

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
