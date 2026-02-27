import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class AllTimeCategoryReportScreen extends StatefulWidget {
  const AllTimeCategoryReportScreen({super.key});

  @override
  State<AllTimeCategoryReportScreen> createState() => _AllTimeCategoryReportScreenState();
}

class _AllTimeCategoryReportScreenState extends State<AllTimeCategoryReportScreen> {
  bool _isExpenseTab = true;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Ăn uống', 'amount': 0, 'percent': 0.0, 'icon': Icons.restaurant, 'color': Colors.orange},
    {'name': 'Chi tiêu hàng ngày', 'amount': 120000, 'percent': 95.5, 'icon': Icons.local_mall, 'color': Colors.green},
    {'name': 'Quần áo', 'amount': 5656, 'percent': 4.5, 'icon': Icons.checkroom, 'color': Colors.blue},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Toàn thời gian')),
      body: Column(
        children: [
          _buildTabs(),
          _buildPieChart(),
          const Divider(height: 1, color: Colors.white24),
          Expanded(child: _buildCategoryList()),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _isExpenseTab = true),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _isExpenseTab ? Colors.blue : Colors.transparent, width: 2))),
              child: Center(child: Text('Chi tiêu', style: TextStyle(color: _isExpenseTab ? Colors.blue : Colors.grey, fontWeight: FontWeight.bold))),
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _isExpenseTab = false),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: !_isExpenseTab ? Colors.blue : Colors.transparent, width: 2))),
              child: Center(child: Text('Thu nhập', style: TextStyle(color: !_isExpenseTab ? Colors.blue : Colors.grey, fontWeight: FontWeight.bold))),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPieChart() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 0,
              centerSpaceRadius: 60,
              sections: _categories.map((cat) {
                return PieChartSectionData(
                  color: cat['color'],
                  value: cat['amount'] > 0 ? cat['amount'].toDouble() : 0.1,
                  title: '',
                  radius: 40,
                );
              }).toList(),
            ),
          ),
          // Text ở giữa
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('95,5 %', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('Chi tiêu hàng ngày', style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildCategoryList() {
    return ListView.separated(
      itemCount: _categories.length,
      separatorBuilder: (context, index) => const Divider(height: 1, color: Colors.white12),
      itemBuilder: (context, index) {
        final cat = _categories[index];
        return ListTile(
          leading: Icon(cat['icon'], color: cat['color'], size: 32),
          title: Text(cat['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${cat['amount'] == 0 ? '0' : NumberFormat('#,###').format(cat['amount'])}đ', style: const TextStyle(fontSize: 16)),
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
