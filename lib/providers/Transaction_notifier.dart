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
    // Lắng nghe accountProvider để lấy thông tin người dùng đang đăng nhập
    final account = ref.watch(accountProvider).value;
    
    // Nếu có người dùng đăng nhập, lấy giao dịch của người đó. Nếu không, trả về danh sách rỗng.
    if (account != null && account.accountId != null) {
      return await _transactionDAO.getTransactionsByAccount(account.accountId!);
    }
    return [];
  }

  Future<void> addTransaction(Transaction transaction) async {
    final account = ref.read(accountProvider).value;
    if (account == null || account.accountId == null) return;

    // Tự động gán accountId từ session hiện tại vào giao dịch mới
    final txWithAccount = Transaction(
      accountId: account.accountId!,
      categoryId: transaction.categoryId,
      transactionType: transaction.transactionType,
      amount: transaction.amount,
      note: transaction.note,
      transactionDate: transaction.transactionDate,
    );

    await _transactionDAO.insertTransaction(txWithAccount);
    
    // Cập nhật số dư tài khoản thông qua accountProvider (giữ nguyên logic cũ của bạn)
    await ref.read(accountProvider.notifier).updateBalance(
      txWithAccount.amount, 
      txWithAccount.transactionType == 'income'
    );
    
    ref.invalidateSelf();
    await future;
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final transactions = await future;
    final oldTx = transactions.firstWhere((t) => t.transactionId == transaction.transactionId);
    
    // Hoàn tác số dư cũ
    await ref.read(accountProvider.notifier).updateBalance(
      oldTx.amount, 
      oldTx.transactionType != 'income'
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
