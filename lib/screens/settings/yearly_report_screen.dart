import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class YearlyReportScreen extends StatefulWidget {
  const YearlyReportScreen({super.key});

  @override
  State<YearlyReportScreen> createState() => _YearlyReportScreenState();
}

class _YearlyReportScreenState extends State<YearlyReportScreen> {
  int _selectedTab = 0; // 0: Chi tiêu, 1: Thu nhập, 2: Tổng
  int _currentYear = 2026;

  // Mock data cho các tháng (Ví dụ tháng 2 có 120,000đ chi tiêu)
  final List<double> _monthlyData = [0, 120000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
  final double _totalAmount = 120000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo trong năm'),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_today), onPressed: () {})
        ],
      ),
      body: Column(
        children: [
          _buildYearSelector(),
          _buildTabs(),
          _buildBarChart(),
          const Divider(height: 1, color: Colors.white24),
          Expanded(child: _buildMonthList()),
        ],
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
          Text('$_currentYear(01/01 - 31/12)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
            border: Border(bottom: BorderSide(color: isSelected ? Colors.transparent : Colors.black, width: 2)),
          ),
          child: Center(
            child: Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ),
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    return Container(
      height: 250,
      padding: const EdgeInsets.only(top: 32, right: 16, left: 8, bottom: 16),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 140000,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Text('T${value.toInt() + 1}', style: const TextStyle(color: Colors.grey, fontSize: 10));
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Text('${NumberFormat('#,###').format(value)}đ', style: const TextStyle(color: Colors.white, fontSize: 10));
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(color: Colors.white12, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(12, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: _monthlyData[index],
                  color: Colors.lightBlue,
                  width: 16,
                  borderRadius: BorderRadius.zero,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildMonthList() {
    return ListView(
      children: [
        _buildListItem('Tổng', _totalAmount, isHeader: true, textColor: Colors.lightBlue),
        ...List.generate(12, (index) {
          return _buildListItem('Tháng ${index + 1}', _monthlyData[index]);
        }),
      ],
    );
  }

  Widget _buildListItem(String title, double amount, {bool isHeader = false, Color textColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white12, width: 1))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: isHeader ? 18 : 16, fontWeight: FontWeight.bold)),
          Text(
            '${amount == 0 ? '0' : NumberFormat('#,###').format(amount)}đ',
            style: TextStyle(fontSize: isHeader ? 18 : 16, fontWeight: FontWeight.bold, color: textColor),
          ),
        ],
      ),
    );
  }
}
