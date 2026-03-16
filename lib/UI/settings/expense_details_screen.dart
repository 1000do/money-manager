import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_manager/providers/Expense_Record_notifier.dart';

import '../../Models/ExpenseRecord.dart';
import '../../Models/Transaction.dart';
import 'expense_settings_screen.dart';
import 'package:fl_chart/fl_chart.dart';

class ExpenseDetailsScreen extends ConsumerWidget {
  const ExpenseDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseAsync = ref.watch(expenseRecordProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết chi tiêu')),
      body: expenseAsync.when(
        data: (data) {
          final record = data['expense_record'] as ExpenseRecord;
          final transactions = data['expense_transactions'] as List<Transaction>? ?? [];

          // 1. Prepare Data for Time-Series
          final startDate = DateTime.parse(record.startDate);
          final endDate = DateTime.parse(record.endDate);
          final totalDays = endDate.difference(startDate).inDays + 1;

          // Group transactions by day and calculate cumulative sum
          Map<int, double> dailySum = {};
          for (var t in transactions) {
            final tDate = DateTime.tryParse(t.transactionDate!);
            final dayIndex = tDate?.difference(startDate).inDays;
            dailySum[dayIndex!] = (dailySum[dayIndex] ?? 0) + t.amount;
          }

          List<FlSpot> spots = [];
          double cumulative = 0;
          for (int i = 0; i < totalDays; i++) {
            cumulative += dailySum[i] ?? 0;
            // Only add spots up to "today" to avoid flat-lining in the future
            if (startDate.add(Duration(days: i)).isBefore(DateTime.now().add(const Duration(days: 1)))) {
              spots.add(FlSpot(i.toDouble(), cumulative));
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Period & Settings Row (already in your code)
              _buildPeriodHeader(context, record),
              const SizedBox(height: 24), // Reduced height to fit the new text

              // --- NEW SUMMARY SECTION ---
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Tổng chi tiêu hiện tại",
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  Text(
                    NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(cumulative),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 2. The Chart
              SizedBox(
                height: 300,
                child: LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        barWidth: 3,
                        color: Colors.blue,
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.blue.withValues(alpha:0.1),
                        ),
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                    // Threshold Lines
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        if (record.limitToggle)
                          HorizontalLine(
                            y: record.limitAmount ?? 0,
                            color: Colors.red.withValues(alpha: 0.8),
                            strokeWidth: 2,
                            dashArray: [5, 5],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              labelResolver: (line) => 'Báo động',
                              style: const TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        if (record.warningToggle)
                          HorizontalLine(
                            y: record.warningAmount ?? 0,
                            color: Colors.orange.withValues(alpha:0.8),
                            strokeWidth: 2,
                            dashArray: [5, 5],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              labelResolver: (line) => 'Cảnh báo',
                              style: const TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                    titlesData: FlTitlesData(
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (value, meta) {
                            // HIDE the top-most title to keep it clean
                            if (value == meta.max) return const SizedBox.shrink();

                            return Text(
                              NumberFormat.compact().format(value),
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          interval: (totalDays / 5).toDouble(), // Show ~5 labels
                          // interval: totalDays - 1, // Show ~5 labels
                          getTitlesWidget: (value, meta) {
                            final date = startDate.add(Duration(days: value.toInt()));
                            return Text(DateFormat('dd/MM').format(date), style: const TextStyle(fontSize: 10));
                          },
                        ),
                      ),
                    ),
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),

              const Divider(height: 32),
              // Category Breakdown (existing logic)
              const Text("Cơ cấu chi tiêu", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              ..._buildCategoryList(transactions, cumulative),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }

// ... (Helper widgets for _buildPeriodHeader and _buildCategoryList)
  Widget _buildPeriodHeader(BuildContext context, ExpenseRecord record) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${_formatDate(record.startDate)} - ${_formatDate(record.endDate)}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        // // Period Selection "Dropdown" (UI only for now as per description)
        // InkWell(
        //   onTap: () {
        //     // TODO: Implement actual period switching logic in the Notifier
        //     ScaffoldMessenger.of(context).showSnackBar(
        //       const SnackBar(content: Text("Tính năng chuyển chu kỳ đang phát triển")),
        //     );
        //   },
        //   child: Container(
        //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        //     decoration: BoxDecoration(
        //       border: Border.all(color: Colors.grey.shade300),
        //       borderRadius: BorderRadius.circular(8),
        //     ),
        //     child: Row(
        //       children: [
        //         const Icon(Icons.calendar_month, size: 18, color: Colors.blue),
        //         const SizedBox(width: 8),
        //         Text(
        //           '${_formatDate(record.startDate)} - ${_formatDate(record.endDate)}',
        //           style: const TextStyle(fontWeight: FontWeight.w600),
        //         ),
        //         const Icon(Icons.arrow_drop_down),
        //       ],
        //     ),
        //   ),
        // ),
        // Quick Settings Icon
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: Colors.white),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ExpenseSettingsScreen()),
          ),
        ),
      ],
    );
  }

  // Helper to format date inside the header
  String _formatDate(String dateStr) {
    DateTime date = DateTime.parse(dateStr);
    return DateFormat.MMMd('vi_VN').format(date);
  }

  List<Widget> _buildCategoryList(List<Transaction> transactions, double totalCumulative) {
    // 1. Group transactions by category name
    final Map<String, double> categoryTotals = {};
    final Map<String, int?> categoryIcons = {};

    for (var t in transactions) {
      final name = t.categoryName ?? "Khác";
      categoryTotals[name] = (categoryTotals[name] ?? 0) + t.amount;
      categoryIcons[name] = t.categoryIcon;
    }

    // 2. Sort categories by amount (Highest first)
    final sortedCategories = categoryTotals.keys.toList()
      ..sort((a, b) => categoryTotals[b]!.compareTo(categoryTotals[a]!));

    // 3. Define the color palette for top 7
    final List<Color> topColors = [
      Colors.red,
      Colors.deepOrange,
      Colors.orange,
      Colors.amber,
      Colors.yellow,
      Colors.lime,
      Colors.green,
    ];

    return sortedCategories.asMap().entries.map((entry) {
      final index = entry.key;
      final catName = entry.value;
      final amount = categoryTotals[catName]!;

      // Calculate contribution percentage
      final double percentage = totalCumulative > 0 ? amount / totalCumulative : 0;

      // 4. Determine color based on rank
      final Color categoryColor = index < topColors.length
          ? topColors[index]
          : Colors.blue;

      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          children: [
            // Leading: Category Icon with the specific category color
            CircleAvatar(
              backgroundColor: categoryColor.withValues(alpha: 0.1),
              child: Icon(
                IconData(categoryIcons[catName] ?? Icons.category.codePoint,
                    fontFamily: 'MaterialIcons'),
                color: categoryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            // Content: Name, Amount, and Color-coded Filled Bar
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(catName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(amount),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // The "Filled Bar" using the category's assigned color
                  Stack(
                    children: [
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: percentage,
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}