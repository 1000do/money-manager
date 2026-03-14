import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// === THÊM MỚI IMPORT ===
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_manager/providers/Transaction_notifier.dart';
import 'package:money_manager/Models/Transaction.dart';

// === SỬA: StatelessWidget -> ConsumerWidget ===
class AllTimeReportScreen extends ConsumerWidget {
  const AllTimeReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // === LẤY DỮ LIỆU TỪ PROVIDER ===
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Báo cáo toàn kì')),
      body: transactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Lỗi: $err')),
        data: (allTransactions) {
          // --- LOGIC TÍNH TOÁN DỮ LIỆU THẬT ---
          double income = 0;
          double expense = 0;
          const double initialBalance = 0; // Bạn có thể lấy từ AccountNotifier nếu có

          for (var t in allTransactions) {
            if (t.transactionType == 'income') {
              income += t.amount;
            } else {
              expense += t.amount;
            }
          }

          final total = income - expense;
          final finalTotal = total + initialBalance;

          return ListView(
            children: [
              const SizedBox(height: 16),
              _buildRow('Thu nhập', income, color: Colors.blueAccent),
              const Divider(height: 1, color: Colors.white12),
              _buildRow('Chi tiêu', expense, color: Colors.redAccent),
              const Divider(height: 1, color: Colors.white12),
              _buildRow('Tổng', total, isBold: true),

              const SizedBox(height: 32),

              _buildRow('Số dư ban đầu', initialBalance),
              const Divider(height: 1, color: Colors.white12),
              _buildRow('Tổng', finalTotal, isBold: true, color: finalTotal >= 0 ? Colors.greenAccent : Colors.redAccent),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRow(String title, double amount, {bool isBold = false, Color? color}) {
    return Container(
      color: const Color(0xFF1E1E1E),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            '${NumberFormat('#,###').format(amount)} đ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}