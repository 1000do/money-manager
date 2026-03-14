import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../Models/Account.dart';
import '../DAO/AccountDAO.dart';

part 'account_notifier.g.dart';

@Riverpod(keepAlive: true)
class AccountNotifier extends _$AccountNotifier {
  final AccountDAO _accountDAO = AccountDAO();

  @override
  Future<Account?> build() async {
    // Sử dụng Model Account từ file Models/Account.dart
    return await _accountDAO.getAccountById(1);
  }

  Future<void> updateBalance(double amount, bool isIncome) async {
    final currentAccount = state.value;
    if (currentAccount == null) return;

    double newBalance = isIncome 
        ? currentAccount.balance + amount 
        : currentAccount.balance - amount;

    await _accountDAO.updateBalance(currentAccount.accountId!, newBalance);
    
    // Làm mới dữ liệu từ DB
    ref.invalidateSelf();
    await future;
  }

  Future<void> setInitialBalance(double balance) async {
    final currentAccount = state.value;
    if (currentAccount == null) return;

    await _accountDAO.updateBalance(currentAccount.accountId!, balance);
    
    // Làm mới dữ liệu từ DB
    ref.invalidateSelf();
    await future;
  }
}
