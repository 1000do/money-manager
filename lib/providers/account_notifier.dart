import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Models/Account.dart';
import '../DAO/AccountDAO.dart';

part 'account_notifier.g.dart';

@Riverpod(keepAlive: true)
class AccountNotifier extends _$AccountNotifier {
  final AccountDAO _accountDAO = AccountDAO();
  static const String _keyAccountId = 'logged_in_account_id';

  @override
  Future<Account?> build() async {
    final prefs = await SharedPreferences.getInstance();
    final int? accountId = prefs.getInt(_keyAccountId);
    if (accountId != null) {
      return await _accountDAO.getAccountById(accountId);
    }
    return null;
  }

  Future<bool> login(String phone, String password) async {
    final account = await _accountDAO.login(phone, password);
    if (account != null && account.accountId != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyAccountId, account.accountId!);
      state = AsyncData(account);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAccountId);
    state = const AsyncData(null);
  }

  Future<void> updateBalance(double amount, bool isIncome) async {
    final currentAccount = state.value;
    if (currentAccount == null) return;

    double newBalance = isIncome 
        ? currentAccount.balance + amount 
        : currentAccount.balance - amount;

    await _accountDAO.updateBalance(currentAccount.accountId!, newBalance);
    
    ref.invalidateSelf();
    await future;
  }
}
