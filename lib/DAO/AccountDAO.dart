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
}
