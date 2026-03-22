import '../Database/DatabaseHelper.dart';
import '../Models/Transaction.dart';

class TransactionDAO {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertTransaction(Transaction transaction) async {
    final db = await _dbHelper.database;
    // return await db.insert('transactions', transaction.toMap());
    int id = await db.insert('transactions', transaction.toMap());
    print('Transaction inserted with ID: $id');
    return id;
  }

  Future<int> updateTransaction(Transaction transaction) async {
    final db = await _dbHelper.database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'transaction_id = ?',
      whereArgs: [transaction.transactionId],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('transactions', where: 'transaction_id = ?', whereArgs: [id]);
  }

  Future<List<Transaction>> getAllTransactions() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT t.*, c.category_name, c.category_icon
      FROM transactions t
      JOIN categories c ON t.category_id = c.category_id
      ORDER BY t.transaction_date DESC, t.transaction_id DESC
    ''');
    return List.generate(maps.length, (i) => Transaction.fromMap(maps[i]));
  }

  Future<List<Transaction>> getTransactionsByAccount(int accountId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT t.*, c.category_name, c.category_icon
      FROM transactions t
      JOIN categories c ON t.category_id = c.category_id
      WHERE t.account_id = ?
      ORDER BY t.transaction_date DESC
    ''', [accountId]);
    return List.generate(maps.length, (i) => Transaction.fromMap(maps[i]));
  }

  Future<List<Transaction>> getExpenseTransactionsByDateRange(int accountId, DateTime startDate,DateTime endDate) async {
    final db = await _dbHelper.database;

    final maps = await db.query('expenses_view',
      where: 'account_id = ? AND transaction_date BETWEEN ? AND ?',
      whereArgs: [accountId,
        startDate.toIso8601String().split('T')[0],
        endDate.toIso8601String().split('T')[0]
      ],
      orderBy: 'transaction_date ASC'
    );

    // return maps.map((expense) => Transaction.fromMap(expense)).toList();
    return List.generate(maps.length, (i) => Transaction.fromMap(maps[i]));

  }
  // Hàm lấy dữ liệu để xuất file CSV
  Future<List<Map<String, dynamic>>> getAllTransactionsForExport() async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
      SELECT t.transaction_date, c.category_name, t.transaction_type, t.amount, t.note
      FROM transactions t
      JOIN categories c ON t.category_id = c.category_id
      ORDER BY t.transaction_date DESC
    ''');
  }
  // Hàm xóa toàn bộ giao dịch của một tài khoản để ghi đè dữ liệu mới
  Future<void> deleteAllTransactions(int accountId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'transactions',
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
  }

}
