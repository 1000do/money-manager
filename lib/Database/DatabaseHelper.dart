import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const _databaseName = 'expense_management.db';
  // Nâng version lên 3 để thêm bảng trung gian account_categories
  // Nâng version lên 4 để thêm bảng budget_limit, notifications
  // Nâng version lên 5 để thêm sửa bảng budget_limit, notifications
  // Nâng version lên 6 để đổi bảng budget_limit thành expense_records
  // Nâng version lên 7 để thêm cột account_id vô expense_records
  // Nâng version lên 8 để thêm expense_view
  // Nâng version lên 9 để sửa expense_view (join categories)
  // Nâng version lên 10 để sửa expense_view (add more columns to match with model)
  // Nâng version lên 11 để tạo defaultAccount và nối account_categories
  // Nâng version lên 12 để thêm cột balance vô accounts
  // Nâng version lên 13 để cho balance âm đc
  // Nâng version lên 14 để thêm cột email vô accounts
  static const _databaseVersion = 13;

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
          await db.execute('DROP TABLE IF EXISTS budget_limit');
          await db.execute('DROP TABLE IF EXISTS expense_records');
          await db.execute('DROP TABLE IF EXISTS notifications');
          await db.execute('DROP VIEW IF EXISTS expenses_view');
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
      email TEXT NOT NULL,
      balance REAL NOT NULL DEFAULT 0,
      created_date TEXT,
      status INTEGER DEFAULT 1
    )
    ''');

    final Map<String,dynamic> defaultAccount =
    {
      'account_id' : 1,
      'phone': '0123456789',
      'password':'123456',
      'name':'admin',
      'email': 'admin@systemmail.com',
      'balance': 0.0,
      'created_date':'2026-01-01',
      'status': 1
    };

    int accountId = await db.insert('accounts', defaultAccount);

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
      int catId = await db.insert('categories', cat);
      // ADD THIS: Link to account 1 immediately so they show up in the UI
      await db.insert('account_categories', {
        'account_id': accountId,
        'category_id': catId,
      });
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


    await db.execute('''
    CREATE TABLE expense_records(
      record_id INTEGER PRIMARY KEY AUTOINCREMENT,
      account_id INTEGER NOT NULL,
      warning_amount REAL NOT NULL,
      limit_amount REAL NOT NULL,
      start_date TEXT NOT NULL,
      end_date TEXT NOT NULL,
      warning_toggle INTEGER NOT NULL DEFAULT 0 CHECK(warning_toggle IN(0,1)),
      limit_toggle INTEGER NOT NULL DEFAULT 0 CHECK(limit_toggle IN (0,1)),
      FOREIGN KEY (account_id) REFERENCES accounts(account_id)
    )
    ''');


    await db.execute('''
    CREATE TABLE notifications(
      notification_id INTEGER PRIMARY KEY AUTOINCREMENT,
      account_id INTEGER NOT NULL,
      message TEXT NOT NULL,
      created_date TEXT NOT NULL,
      is_read INTEGER NOT NULL DEFAULT 0 CHECK(is_read IN (0,1)),
      FOREIGN KEY(account_id) REFERENCES accounts(account_id)
    )
    ''');

    await db.execute('''
    CREATE VIEW expenses_view AS
    SELECT t.transaction_id, t.account_id, t.category_id, t.transaction_type,
    t.amount, t.note, t.transaction_date, c.category_name, c.category_icon
    FROM transactions t
    JOIN categories c 
    ON t.category_id = c.category_id
    WHERE transaction_type = 'expense';
    ''');

  }
}
