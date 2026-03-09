import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AllTimeReportScreen extends StatelessWidget {
  const AllTimeReportScreen({super.key});

  final double income = 300000;
  final double expense = 120000;
  final double initialBalance = 0;

  @override
  Widget build(BuildContext context) {
    final total = income - expense;
    final finalTotal = total + initialBalance;

    return Scaffold(
      appBar: AppBar(title: const Text('Báo cáo toàn kì')),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _buildRow('Thu nhập', income),
          const Divider(height: 1, color: Colors.white12),
          _buildRow('Chi tiêu', expense),
          const Divider(height: 1, color: Colors.white12),
          _buildRow('Tổng', total, isBold: true),

          const SizedBox(height: 32),

          _buildRow('Số dư ban đầu', initialBalance),
          const Divider(height: 1, color: Colors.white12),
          _buildRow('Tổng', finalTotal, isBold: true),
        ],
      ),
    );
  }

  Widget _buildRow(String title, double amount, {bool isBold = false}) {
    return Container(
      color: const Color(0xFF1E1E1E),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            '${amount == 0 ? '0' : NumberFormat('#,###').format(amount)} đ',
            style: TextStyle(fontSize: 16, fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}
