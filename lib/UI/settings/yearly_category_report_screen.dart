import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
// === THÊM MỚI IMPORT ===
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_manager/providers/Transaction_notifier.dart';
import 'package:money_manager/Models/Transaction.dart';

// === SỬA: StatefulWidget -> ConsumerStatefulWidget ===
class YearlyCategoryReportScreen extends ConsumerStatefulWidget {
  const YearlyCategoryReportScreen({super.key});

  @override
  ConsumerState<YearlyCategoryReportScreen> createState() => _YearlyCategoryReportScreenState();
}

class _YearlyCategoryReportScreenState extends ConsumerState<YearlyCategoryReportScreen> {
  int _currentYear = DateTime.now().year;
  bool _isExpenseTab = true;

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo danh mục trong năm'),
      ),
      body: transactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Lỗi: $err')),
        data: (allTransactions) {
          // --- LOGIC TÍNH TOÁN DỮ LIỆU THẬT ---
          double totalIncome = 0;
          double totalExpense = 0;
          Map<String, Map<String, dynamic>> categoryMap = {};

          for (var t in allTransactions) {
            if (t.transactionDate == null) continue;
            final date = DateTime.parse(t.transactionDate!);
            if (date.year != _currentYear) continue;

            if (t.transactionType == 'income') {
              totalIncome += t.amount;
            } else {
              totalExpense += t.amount;
            }

            if (t.transactionType == (_isExpenseTab ? 'expense' : 'income')) {
              final name = t.categoryName ?? 'Khác';
              if (!categoryMap.containsKey(name)) {
                categoryMap[name] = {
                  'name': name,
                  'amount': 0.0,
                  'icon': IconData(t.categoryIcon ?? Icons.help.codePoint, fontFamily: 'MaterialIcons'),
                  'color': Colors.primaries[categoryMap.length % Colors.primaries.length],
                };
              }
              categoryMap[name]!['amount'] += t.amount;
            }
          }

          final currentTotal = _isExpenseTab ? totalExpense : totalIncome;
          final categoryList = categoryMap.values.map((cat) {
            final percent = currentTotal > 0 ? (cat['amount'] / currentTotal * 100) : 0.0;
            return {
              ...cat,
              'percent': double.parse(percent.toStringAsFixed(1)),
            };
          }).toList()..sort((a, b) => b['amount'].compareTo(a['amount']));

          return Column(
            children: [
              _buildYearSelector(),
              _buildTabs(),
              _buildPieChart(categoryList),
              const Divider(height: 1, color: Colors.white24),
              Expanded(child: _buildCategoryList(categoryList)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildYearSelector() {
    return Container(
      color: const Color(0xFF2C2C2C),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => _currentYear--)),
          Text('$_currentYear', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => _currentYear++)),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        _tabItem('Chi tiêu', _isExpenseTab, () => setState(() => _isExpenseTab = true)),
        _tabItem('Thu nhập', !_isExpenseTab, () => setState(() => _isExpenseTab = false)),
      ],
    );
  }

  Widget _tabItem(String title, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: active ? Colors.blue : Colors.transparent, width: 2))),
          child: Center(child: Text(title, style: TextStyle(color: active ? Colors.blue : Colors.grey, fontWeight: FontWeight.bold))),
        ),
      ),
    );
  }

  Widget _buildPieChart(List<Map<String, dynamic>> list) {
    if (list.isEmpty) return const SizedBox(height: 250, child: Center(child: Text("Không có dữ liệu")));

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 60,
              sections: list.map((cat) {
                return PieChartSectionData(
                  color: cat['color'],
                  value: cat['amount'].toDouble(),
                  title: '',
                  radius: 40,
                );
              }).toList(),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${list.first['percent']}%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(list.first['name'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildCategoryList(List<Map<String, dynamic>> list) {
    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (context, index) => const Divider(height: 1, color: Colors.white12),
      itemBuilder: (context, index) {
        final cat = list[index];
        return ListTile(
          leading: Icon(cat['icon'], color: cat['color'], size: 32),
          title: Text(cat['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${NumberFormat('#,###').format(cat['amount'])}đ', style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              SizedBox(width: 40, child: Text('${cat['percent']}%', textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 12))),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        );
      },
    );
  }
}