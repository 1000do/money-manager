import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/Transaction_notifier.dart';
import '../../Models/Transaction.dart';
import 'transaction_form.dart';

class InputScreen extends ConsumerWidget {
  const InputScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text('Sổ thu chi', style: TextStyle(color: Colors.white, fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return const Center(
              child: Text(
                'Chưa có giao dịch nào.\nNhấn nút + để thêm.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionDialog(context),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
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
      onDismissed: (direction) {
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
        title: Row(
          children: [
            Text(
              transaction.categoryName ?? 'Chưa phân loại',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Text(
              '${isIncome ? '+' : '-'}${currencyFormat.format(transaction.amount)}đ',
              style: TextStyle(color: amountColor, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        subtitle: Text(
          '${transaction.transactionDate} ${transaction.note != null ? "- " + transaction.note! : ""}',
          style: const TextStyle(color: Colors.grey, fontSize: 12),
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
