import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class CategoryDetailScreen extends StatelessWidget {
  final String categoryName;
  final IconData categoryIcon;
  final Color categoryColor;
  final double totalAmount;
  final DateTime month;

  const CategoryDetailScreen({
    super.key,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.totalAmount,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$categoryName (T${month.month}) ${NumberFormat('#,###').format(totalAmount)}đ'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildBarChart(),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Colors.white24),
          _buildTransactionHeader(),
          Expanded(child: _buildTransactionList()),
        ],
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
          maxY: 140000, // Thay đổi linh hoạt theo dữ liệu thực tế
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const style = TextStyle(color: Colors.grey, fontSize: 10);
                  String text;
                  switch (value.toInt()) {
                    case 0: text = 'T9'; break;
                    case 1: text = 'T10'; break;
                    case 2: text = 'T11'; break;
                    case 3: text = 'T12'; break;
                    case 4: text = '01/2026'; break;
                    case 5: text = 'T2'; break;
                    default: text = ''; break;
                  }
                  return SideTitleWidget(axisSide: meta.axisSide, child: Text(text, style: style));
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${NumberFormat('#,###').format(value)}đ',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  );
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
          barGroups: [
            _buildBarGroup(0, 0),
            _buildBarGroup(1, 0),
            _buildBarGroup(2, 0),
            _buildBarGroup(3, 0),
            _buildBarGroup(4, 0),
            _buildBarGroup(5, 120000, isCurrentMonth: true), // Mock dữ liệu tháng T2
          ],
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y, {bool isCurrentMonth = false}) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isCurrentMonth ? categoryColor : Colors.grey,
          width: 24,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
        ),
      ],
      showingTooltipIndicators: [0], // Để luôn hiện số trên đầu cột nếu muốn
    );
  }

  Widget _buildTransactionHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF2C2C2C),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('23/02/2026 (T.2)', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(
            '-${NumberFormat('#,###').format(totalAmount)}đ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList() {
    return ListView.builder(
      itemCount: 1, // Mock 1 giao dịch
      itemBuilder: (context, index) {
        return ListTile(
          leading: Icon(categoryIcon, color: categoryColor, size: 32),
          title: Text(categoryName, style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: Text(
            '${NumberFormat('#,###').format(totalAmount)}đ',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        );
      },
    );
  }
}
