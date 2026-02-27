import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'category_detail_screen.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime _focusedMonth = DateTime(2026, 2);
  bool _isExpenseTab = true; // true: Chi tiêu, false: Thu nhập

  // Dữ liệu Mock
  final double totalExpense = 125656;
  final double totalIncome = 304464;

  final List<Map<String, dynamic>> _expenseCategories = [
    {'name': 'Chi tiêu hàng ngày', 'amount': 120000, 'percent': 95.5, 'icon': Icons.local_mall, 'color': Colors.green},
    {'name': 'Ăn uống', 'amount': 0, 'percent': 0.0, 'icon': Icons.restaurant, 'color': Colors.orange},
  ];

  final List<Map<String, dynamic>> _incomeCategories = [
    {'name': 'Tiền lương', 'amount': 300000, 'percent': 98.5, 'icon': Icons.account_balance_wallet, 'color': Colors.green},
    {'name': 'Thu nhập khác', 'amount': 4464, 'percent': 1.5, 'icon': Icons.monetization_on, 'color': Colors.blue},
  ];

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + offset, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildMonthSelector(),
            _buildSummaryGrid(),
            const SizedBox(height: 16),
            _buildTabSelector(),
            _buildPieChart(),
            _buildCategoryList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => _changeMonth(-1)),
            Row(
              children: [
                Text(
                  DateFormat('MM/yyyy').format(_focusedMonth),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.calendar_today, size: 18),
              ],
            ),
            IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => _changeMonth(1)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryGrid() {
    final netIncome = totalIncome - totalExpense;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            // Row 1: Chi tiêu & Thu nhập
            Row(
              children: [
                Expanded(child: _buildSummaryCell('Chi tiêu', '-${NumberFormat('#,###').format(totalExpense)}đ', Colors.red, showRightBorder: true)),
                Expanded(child: _buildSummaryCell('Thu nhập', '+${NumberFormat('#,###').format(totalIncome)}đ', Colors.blue)),
              ],
            ),
            const Divider(height: 1, color: Colors.grey),
            // Row 2: Thu chi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  const Text('Thu chi', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    '${netIncome >= 0 ? '+' : ''}${NumberFormat('#,###').format(netIncome)}đ',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Colors.grey),
            // Row 3: Số dư đầu kì & Số dư
            Row(
              children: [
                Expanded(child: _buildSummaryCell('Số dư đầu kì', '+0đ', Colors.white, showRightBorder: true)),
                Expanded(child: _buildSummaryCell('Số dư', '+${NumberFormat('#,###').format(netIncome)}đ', Colors.white)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCell(String title, String amount, Color amountColor, {bool showRightBorder = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: showRightBorder ? const Border(right: BorderSide(color: Colors.grey, width: 1)) : null,
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(amount, style: TextStyle(color: amountColor, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTabSelector() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _isExpenseTab = true),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: _isExpenseTab ? Colors.blue : Colors.transparent, width: 2)),
              ),
              child: Center(child: Text('Chi tiêu', style: TextStyle(color: _isExpenseTab ? Colors.blue : Colors.grey, fontWeight: FontWeight.bold))),
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _isExpenseTab = false),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: !_isExpenseTab ? Colors.blue : Colors.transparent, width: 2)),
              ),
              child: Center(child: Text('Thu nhập', style: TextStyle(color: !_isExpenseTab ? Colors.blue : Colors.grey, fontWeight: FontWeight.bold))),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPieChart() {
    final list = _isExpenseTab ? _expenseCategories : _incomeCategories;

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
              sections: list.map((cat) {
                return PieChartSectionData(
                  color: cat['color'],
                  value: cat['amount'] > 0 ? cat['amount'].toDouble() : 1, // Để hiển thị slice nhỏ nếu = 0
                  title: '',
                  radius: 40,
                );
              }).toList(),
            ),
          ),
          // Hiển thị text ở giữa
          if (list.isNotEmpty)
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

  Widget _buildCategoryList() {
    final list = _isExpenseTab ? _expenseCategories : _incomeCategories;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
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
              SizedBox(
                width: 40,
                child: Text('${cat['percent']}%', textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
          onTap: () {
            // Chuyển sang màn hình Chi tiết danh mục
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CategoryDetailScreen(
                  categoryName: cat['name'],
                  categoryIcon: cat['icon'],
                  categoryColor: cat['color'],
                  totalAmount: cat['amount'].toDouble(),
                  month: _focusedMonth,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
