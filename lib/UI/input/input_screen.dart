import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/Transaction_notifier.dart';
import '../../providers/account_notifier.dart';
import '../../Models/Transaction.dart';
import 'transaction_form.dart';

class InputScreen extends ConsumerWidget {
  const InputScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionProvider);
    final accountAsync = ref.watch(accountProvider);
    final currencyFormat = NumberFormat("#,###", "vi_VN");

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text('Sổ thu chi', style: TextStyle(color: Colors.white, fontSize: 20)),
      ),
      body: Column(
        children: [
          // Thẻ hiển thị số dư
          accountAsync.when(
            data: (account) => Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2196F3), Color(0xFF005696)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('Số dư khả dụng', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${currencyFormat.format(account?.balance ?? 0)}đ',
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white70, size: 18),
                        onPressed: () => _showInitialBalanceDialog(context, ref, account?.balance ?? 0),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (e, s) => const SizedBox(),
          ),

          Expanded(
            child: transactionsAsync.when(
              data: (transactions) {
                if (transactions.isEmpty) {
                  return const Center(
                    child: Text('Chưa có giao dịch nào.\nNhấn nút + để thêm.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                  );
                }
                return ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return _buildTransactionItem(context, ref, transaction);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Lỗi: $err', style: const TextStyle(color: Colors.red))),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionDialog(context),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showInitialBalanceDialog(BuildContext context, WidgetRef ref, double currentBalance) {
    final controller = TextEditingController(text: currentBalance.toInt().toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Thiết lập số dư ban đầu', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(labelText: 'Số tiền hiện có', labelStyle: TextStyle(color: Colors.grey)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              ref.read(accountProvider.notifier).setInitialBalance(double.parse(controller.text));
              Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(BuildContext context, WidgetRef ref, Transaction transaction) {
    final isIncome = transaction.transactionType == 'income';
    final amountColor = isIncome ? Colors.green : Colors.red;
    final currencyFormat = NumberFormat("#,###", "vi_VN");

    return Dismissible(
      key: Key(transaction.transactionId.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(transactionProvider.notifier).deleteTransaction(transaction.transactionId!);
      },
      child: ListTile(
        onTap: () => _showEditTransactionDialog(context, transaction),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1E1E1E),
          child: Icon(
            IconData(transaction.categoryIcon ?? Icons.category.codePoint, fontFamily: 'MaterialIcons'),
            color: amountColor,
          ),
        ),
        title: Text(transaction.categoryName ?? 'Chưa phân loại', style: const TextStyle(color: Colors.white)),
        subtitle: Text(transaction.transactionDate ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12)),
        trailing: Text(
          '${isIncome ? '+' : '-'}${currencyFormat.format(transaction.amount)}đ',
          style: TextStyle(color: amountColor, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showAddTransactionDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const FractionallySizedBox(
        heightFactor: 0.9,
        child: TransactionForm(isIncome: false),
      ),
    );
  }

  void _showEditTransactionDialog(BuildContext context, Transaction transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.9,
        child: TransactionForm(
          isIncome: transaction.transactionType == 'income',
          isEditMode: true,
          initialTransaction: transaction,
        ),
      ),
    );
  }
}
