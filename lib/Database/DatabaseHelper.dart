import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {

  // Ten database
  static const _databaseName = 'expense_management.db';
  static const _databaseVersion = 1;

  // Singleton
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  // Getter database
  Future<Database> get database async {
    _database ??= await _initDatabases();
    return _database!;
  }

  // Init database
  Future<Database> _initDatabases() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    print("DB Path: $path");

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  // Create tables
  Future<void> _onCreate(Database db, int version) async {

    // 1️⃣ ACCOUNT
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

    // 2️⃣ CATEGORY - Linked to account_id
    await db.execute('''
    CREATE TABLE categories(
      category_id INTEGER PRIMARY KEY AUTOINCREMENT,
      account_id INTEGER NOT NULL,
      category_name TEXT NOT NULL,
      FOREIGN KEY(account_id) REFERENCES accounts(account_id)
    )
    ''');

    // 3️⃣ TRANSACTIONS
    await db.execute('''
    CREATE TABLE transactions(
      transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
      account_id INTEGER NOT NULL,
      category_id INTEGER NOT NULL,
       transaction_type TEXT NOT NULL 
      CHECK(transaction_type IN ('income','expense')),
      amount REAL NOT NULL,
      note TEXT,
      transaction_date TEXT,
      FOREIGN KEY(account_id) REFERENCES accounts(account_id),
      FOREIGN KEY(category_id) REFERENCES categories(category_id)
    )
    ''');

    // 4️⃣ BUDGET LIMITS (không còn category)
    await db.execute('''
    CREATE TABLE budget_limits(
      budget_id INTEGER PRIMARY KEY AUTOINCREMENT,
      account_id INTEGER NOT NULL,
      limit_amount REAL NOT NULL,
      start_date TEXT,
      end_date TEXT,
      FOREIGN KEY(account_id) REFERENCES accounts(account_id)
    )
    ''');

    // 5️⃣ NOTIFICATIONS
    await db.execute('''
    CREATE TABLE notifications(
      notification_id INTEGER PRIMARY KEY AUTOINCREMENT,
      account_id INTEGER NOT NULL,
      message TEXT NOT NULL,
      created_date TEXT,
      is_read INTEGER DEFAULT 0,
      FOREIGN KEY(account_id) REFERENCES accounts(account_id)
    )
    ''');

  }
}
