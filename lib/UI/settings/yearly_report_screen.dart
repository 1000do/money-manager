import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
// === THÊM MỚI IMPORT ===
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_manager/providers/Transaction_notifier.dart';
import 'package:money_manager/Models/Transaction.dart';

// === SỬA: StatefulWidget -> ConsumerStatefulWidget ===
class YearlyReportScreen extends ConsumerStatefulWidget {
  const YearlyReportScreen({super.key});

  @override
  ConsumerState<YearlyReportScreen> createState() => _YearlyReportScreenState();
}

class _YearlyReportScreenState extends ConsumerState<YearlyReportScreen> {
  int _selectedTab = 0; // 0: Chi tiêu, 1: Thu nhập, 2: Tổng
  int _currentYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    // === LẤY DỮ LIỆU TỪ PROVIDER ===
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo trong năm'),
      ),
      body: transactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Lỗi: $err')),
        data: (allTransactions) {
          // --- LOGIC TÍNH TOÁN DỮ LIỆU THẬT ---

          // 1. Khởi tạo mảng 12 tháng (từ T1 đến T12)
          List<double> incomeMonths = List.filled(12, 0.0);
          List<double> expenseMonths = List.filled(12, 0.0);
          List<double> netMonths = List.filled(12, 0.0);

          // 2. Lọc và phân loại giao dịch theo tháng trong năm đã chọn
          for (var t in allTransactions) {
            if (t.transactionDate == null) continue;
            final date = DateTime.parse(t.transactionDate!);

            if (date.year == _currentYear) {
              int monthIndex = date.month - 1; // DateTime.month trả về 1-12
              if (t.transactionType == 'income') {
                incomeMonths[monthIndex] += t.amount;
              } else {
                expenseMonths[monthIndex] += t.amount;
              }
            }
          }

          // Tính toán số dư (Net) cho từng tháng
          for (int i = 0; i < 12; i++) {
            netMonths[i] = incomeMonths[i] - expenseMonths[i];
          }

          // 3. Chọn dữ liệu hiển thị dựa trên Tab đang chọn
          List<double> displayData;
          Color chartColor;
          if (_selectedTab == 0) {
            displayData = expenseMonths;
            chartColor = Colors.redAccent;
          } else if (_selectedTab == 1) {
            displayData = incomeMonths;
            chartColor = Colors.blueAccent;
          } else {
            displayData = netMonths;
            chartColor = Colors.greenAccent;
          }

          double totalYearly = displayData.reduce((a, b) => a + b);

          // Tìm giá trị cao nhất để định thang đo cho biểu đồ
          double maxVal = displayData.reduce((a, b) => a > b ? a : b);
          if (maxVal < 1000) maxVal = 1000; // Tránh lỗi chia cho 0 hoặc chart quá lùn

          return Column(
            children: [
              _buildYearSelector(),
              _buildTabs(),
              _buildBarChart(displayData, chartColor, maxVal),
              const Divider(height: 1, color: Colors.white24),
              Expanded(child: _buildMonthList(displayData, totalYearly, chartColor)),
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
          Text('$_currentYear (01/01 - 31/12)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => _currentYear++)),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        _buildTabItem('Chi tiêu', 0),
        _buildTabItem('Thu nhập', 1),
        _buildTabItem('Tổng', 2),
      ],
    );
  }

  Widget _buildTabItem(String title, int index) {
    bool isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF3A3A3A) : const Color(0xFF1E1E1E),
            border: Border(bottom: BorderSide(color: isSelected ? Colors.blueAccent : Colors.transparent, width: 2)),
          ),
          child: Center(
            child: Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ),
        ),
      ),
    );
  }

  Widget _buildBarChart(List<double> data, Color color, double maxY) {
    return Container(
      height: 220,
      padding: const EdgeInsets.only(top: 20, right: 16, left: 8, bottom: 10),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY * 1.2, // Tăng nhẹ đỉnh để biểu đồ không bị kịch trần
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text('${value.toInt() + 1}', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), // Ẩn cột trái cho gọn
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(12, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: data[index],
                  color: color,
                  width: 12,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildMonthList(List<double> data, double total, Color color) {
    final fmt = NumberFormat('#,###');
    return ListView(
      children: [
        _buildListItem('Tổng cộng', total, isHeader: true, textColor: color),
        ...List.generate(12, (index) {
          return _buildListItem('Tháng ${index + 1}', data[index]);
        }),
      ],
    );
  }

  Widget _buildListItem(String title, double amount, {bool isHeader = false, Color textColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white10, width: 0.5))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: isHeader ? 16 : 14, fontWeight: isHeader ? FontWeight.bold : FontWeight.normal)),
          Text(
            '${amount >= 0 ? '' : '-'}${NumberFormat('#,###').format(amount.abs())}đ',
            style: TextStyle(fontSize: isHeader ? 16 : 14, fontWeight: FontWeight.bold, color: textColor),
          ),
        ],
      ),
    );
  }
}