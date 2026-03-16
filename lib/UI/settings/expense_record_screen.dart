import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_manager/providers/Expense_Record_notifier.dart';
import '../../Models/ExpenseRecord.dart';
import '../../Models/Transaction.dart';
import 'expense_details_screen.dart';
import 'expense_settings_screen.dart';

class ExpenseRecordScreen extends ConsumerWidget {
  const ExpenseRecordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final expenseAsync = ref.watch(expenseRecordProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mức độ chi tiêu')),
      body: expenseAsync.when(
        data: (data) {
          final record = data['expense_record'] as ExpenseRecord?;
          final transactions =
              data['expense_transactions'] as List<Transaction>? ?? [];

          double currentTotal =
              transactions.fold(0, (sum, t) => sum + t.amount);

          double warning = record?.warningAmount ?? 0.0;
          bool warningToggle = record?.warningToggle ?? false;

          double limit = record?.limitAmount ?? 0.0;
          bool limitToggle = record?.limitToggle ?? false;

          double upperBound = limitToggle
              ? limit
              : warningToggle
                  ? warning
                  : currentTotal;
          //DIV/0 guard
          double progress =
              upperBound > 0 ? (currentTotal / upperBound) : currentTotal;
          progress = progress.clamp(0.0, 1.0);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress Bar Section
                Text(
                  NumberFormat.currency(locale: 'vi_VN', symbol: '₫')
                      .format(currentTotal),
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 24,
                  backgroundColor: Colors.grey[300],
                  color: progress > 0.9
                      ? Colors.red
                      : currentTotal >= warning && warningToggle
                          ? Colors.orangeAccent
                          : Colors.greenAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(height: 8),
                Row(
                  // mainAxisAlignment: MainAxisAlignment.between,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        '${formatCycleDate(record?.startDate)} - ${formatCycleDate(record?.endDate)}'),
                    if (limitToggle)
                      Text(
                          'Báo động: ${NumberFormat.compact(locale: 'vi_VN').format(limit)}')
                    else if (warningToggle)
                      Text(
                          'Cảnh báo: ${NumberFormat.compact(locale: 'vi_VN').format(warning)}'),

                  ],
                ),
                const SizedBox(height: 8),
                 Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (warningToggle)
                        Text(
                            'Cảnh báo: ${NumberFormat.compact(locale: 'vi_VN').format(warning)}',
                        style: TextStyle(color: Colors.orangeAccent,fontWeight: FontWeight.bold),),
                      const SizedBox(height: 8),
                      if (limitToggle)
                        Text(
                            'Báo động: ${NumberFormat.compact(locale: 'vi_VN').format(limit)}',
                        style: TextStyle(color: Colors.red,fontWeight: FontWeight.bold),),
                    ],
                  ),
                const SizedBox(height: 32),

                // Navigation Section
                ListTile(
                  title: const Text('Chi tiết'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ExpenseDetailsScreen())),
                ),
                ListTile(
                  title: const Text('Thiết lập hạn mức'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ExpenseSettingsScreen())),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }

// Create a helper for formatting
  String formatCycleDate(String? dateStr) {
    if (dateStr == null) return "N/A";
    try {
      DateTime date = DateTime.parse(dateStr);
      // 'MMMd' gives "May 2". For "May 02", use 'MMMM d'
      return DateFormat.MMMd('vi_VN').format(date);
    } catch (e) {
      print('Error formating date: $e');
      return "N/A";
    }
  }
}
