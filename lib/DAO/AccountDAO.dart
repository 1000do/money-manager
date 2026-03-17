import '../Database/DatabaseHelper.dart';
import '../Models/Account.dart';

class AccountDAO {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Account?> getAccountById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'accounts',
      where: 'account_id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Account.fromJson(maps.first);
    }
    return null;
  }

  Future<int> updateBalance(int accountId, double newBalance) async {
    final db = await _dbHelper.database;
    return await db.update(
      'accounts',
      {'balance': newBalance},
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
  }

  Future<int> register(Account account) async {
    final db = await _dbHelper.database;
    return await db.insert('accounts', account.toJson());
  }

  Future<Account?> login(String phone, String password) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'accounts',
      where: 'phone = ? AND password = ?',
      whereArgs: [phone, password],
    );
    if (maps.isNotEmpty) {
      return Account.fromJson(maps.first);
    }
    return null;
  }

  Future<bool> isPhoneExists(String phone) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'accounts',
      where: 'phone = ?',
      whereArgs: [phone],
    );
    return maps.isNotEmpty;
  }
}
