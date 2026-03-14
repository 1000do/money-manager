import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const _databaseName = 'expense_management.db';
  static const _databaseVersion = 4; // Tăng version để thêm cột balance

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
        if (oldVersion < 4) {
          // Logic nâng cấp cho version 4: Thêm cột balance vào bảng accounts
          await db.execute('ALTER TABLE accounts ADD COLUMN balance REAL DEFAULT 0');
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
      balance REAL DEFAULT 0,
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

    await db.execute('''
    CREATE TABLE account_categories(
      account_id INTEGER NOT NULL,
      category_id INTEGER NOT NULL,
      PRIMARY KEY (account_id, category_id),
      FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE CASCADE,
      FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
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

    // Chèn một tài khoản mặc định để sử dụng
    await db.insert('accounts', {
      'phone': '0000000000',
      'password': '123',
      'name': 'Người dùng mặc định',
      'balance': 0,
      'created_date': DateTime.now().toIso8601String(),
    });
  }
}
