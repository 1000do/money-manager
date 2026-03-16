import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../Models/Transaction.dart';
import '../DAO/TransactionDAO.dart';
import 'account_notifier.dart';

part 'Transaction_notifier.g.dart';

@Riverpod(keepAlive: true)
class TransactionNotifier extends _$TransactionNotifier {
  final TransactionDAO _transactionDAO = TransactionDAO();

  @override
  Future<List<Transaction>> build() async {
    return await _transactionDAO.getAllTransactions();
  }

  Future<void> addTransaction(Transaction transaction) async {
    await _transactionDAO.insertTransaction(transaction);
    // Cập nhật số dư tài khoản
    await ref.read(accountProvider.notifier).updateBalance(
      transaction.amount, 
      transaction.transactionType == 'income'
    );
    ref.invalidateSelf();
    await future;
  }

  Future<void> updateTransaction(Transaction transaction) async {
    // Để đơn giản, ta lấy transaction cũ để hoàn tác số dư trước khi cập nhật
    final transactions = await future;
    final oldTx = transactions.firstWhere((t) => t.transactionId == transaction.transactionId);
    
    // Hoàn tác số dư cũ
    await ref.read(accountProvider.notifier).updateBalance(
      oldTx.amount, 
      oldTx.transactionType != 'income' // Đảo ngược logic để hoàn tác
    );

    await _transactionDAO.updateTransaction(transaction);

    // Cập nhật số dư mới
    await ref.read(accountProvider.notifier).updateBalance(
      transaction.amount, 
      transaction.transactionType == 'income'
    );
    
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteTransaction(int id) async {
    final transactions = await future;
    final txToDelete = transactions.firstWhere((t) => t.transactionId == id);

    // Hoàn tác số dư trước khi xóa
    await ref.read(accountProvider.notifier).updateBalance(
      txToDelete.amount, 
      txToDelete.transactionType != 'income'
    );

    await _transactionDAO.deleteTransaction(id);
    ref.invalidateSelf();
    await future;
  }

  Future<List<Transaction>> getExpenseTransactionsByDateRange(DateTime startDate, DateTime endDate) async{
    // int accountId = ref.read(accountProvider.notifier).getAccountId();
    int accountId = 1; //Mock value
    return await _transactionDAO.getExpenseTransactionsByDateRange(accountId, startDate, endDate);
  }
}
