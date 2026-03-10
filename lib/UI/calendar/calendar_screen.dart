import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../input/transaction_form.dart';


class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth = DateTime(2026, 2);
  DateTime _selectedDate = DateTime(2026, 2, 23);

  // Mock dữ liệu giao dịch cho Calendar
  final Map<DateTime, Map<String, dynamic>> _monthlySummary = {
    DateTime(2026, 2, 23): {'income': 300000, 'expense': 120000},
  };

  // Mock danh sách giao dịch chi tiết của ngày được chọn
  final List<Map<String, dynamic>> _selectedDayTransactions = [
    {
      'id': '1', 'name': 'Ăn uống', 'amount': 0, 'isIncome': false,
      'icon': Icons.restaurant, 'color': Colors.orange, 'categoryId': '1'
    },
    {
      'id': '2', 'name': 'Chi tiêu hàng ngày', 'amount': 120000, 'isIncome': false,
      'icon': Icons.local_mall, 'color': Colors.green, 'categoryId': '2'
    },
    {
      'id': '3', 'name': 'Tiền lương', 'amount': 300000, 'isIncome': true,
      'icon': Icons.account_balance_wallet, 'color': Colors.green, 'categoryId': '10'
    },
  ];

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + offset, 1);
    });
  }

  void _openEditTransaction(Map<String, dynamic> transaction) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Chỉnh sửa giao dịch')),
          body: TransactionForm(
            isIncome: transaction['isIncome'],
            isEditMode: true,
            initialData: {
              'amount': transaction['amount'],
              'categoryId': transaction['categoryId'],
              'date': _selectedDate,
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      // Bọc toàn bộ body vào SingleChildScrollView để có thể trượt lên xuống thoải mái
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildMonthSelector(),
            _buildDaysOfWeek(),
            _buildCalendarGrid(),
            _buildSummaryBlock(),
            const Divider(height: 1, color: Colors.white24),
            _buildSelectedDayHeader(),
            _buildTransactionList(), // Không dùng Expanded nữa để tự mở rộng theo nội dung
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

  Widget _buildDaysOfWeek() {
    final days = ['T.2', 'T.3', 'T.4', 'T.5', 'T.6', 'T.7', 'CN'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: days.map((day) {
          Color color = Colors.grey;
          if (day == 'T.7') color = Colors.blue;
          if (day == 'CN') color = Colors.red;
          return Text(day, style: TextStyle(color: color, fontWeight: FontWeight.bold));
        }).toList(),
      ),
    );
  }

  Widget _buildCalendarGrid() {
    int daysInMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    int firstWeekday = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday; // 1(Mon) - 7(Sun)

    int totalCells = daysInMonth + (firstWeekday - 1);
    int totalRows = (totalCells / 7).ceil();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        // 0.9 là tỷ lệ vừa đủ để ô lịch gọn gàng nhưng vẫn đủ không gian dọc hiển thị tiền
        childAspectRatio: 1.2,
      ),
      itemCount: totalRows * 7,
      itemBuilder: (context, index) {
        if (index < firstWeekday - 1 || index >= totalCells) {
          return Container(
            decoration: BoxDecoration(border: Border.all(color: Colors.white12, width: 0.5)),
          );
        }

        DateTime date = DateTime(_focusedMonth.year, _focusedMonth.month, index - firstWeekday + 2);
        bool isSelected = date.year == _selectedDate.year && date.month == _selectedDate.month && date.day == _selectedDate.day;

        // Mock dữ liệu
        Map<String, dynamic>? dayData;
        _monthlySummary.forEach((key, value) {
          if (key.year == date.year && key.month == date.month && key.day == date.day) {
            dayData = value;
          }
        });

        return GestureDetector(
          onTap: () => setState(() => _selectedDate = date),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF3A3A3A) : Colors.transparent,
              border: Border.all(color: Colors.white12, width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2.0, left: 4.0, bottom: 2.0),
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.white : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (dayData != null) ...[
                  if (dayData!['income'] > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          NumberFormat('#,###').format(dayData!['income']),
                          style: const TextStyle(color: Colors.blue, fontSize: 10, height: 1.1),
                        ),
                      ),
                    ),
                  if (dayData!['expense'] > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          NumberFormat('#,###').format(dayData!['expense']),
                          style: const TextStyle(color: Colors.red, fontSize: 10, height: 1.1),
                        ),
                      ),
                    ),
                ]
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryBlock() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryColumn('Thu nhập', '300,000đ', Colors.blue),
            Container(width: 1, height: 40, color: Colors.grey),
            _buildSummaryColumn('Chi tiêu', '120,000đ', Colors.red),
            Container(width: 1, height: 40, color: Colors.grey),
            _buildSummaryColumn('Tổng', '180,000đ', Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryColumn(String title, String amount, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 4),
        Text(amount, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildSelectedDayHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${DateFormat('dd/MM').format(_selectedDate)} (T.${_selectedDate.weekday + 1})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Text(
            '180,000đ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList() {
    return ListView.builder(
      shrinkWrap: true, // Cuộn chung với SingleChildScrollView bên ngoài
      physics: const NeverScrollableScrollPhysics(), // Tắt cuộn riêng của ListView
      itemCount: _selectedDayTransactions.length,
      itemBuilder: (context, index) {
        final tx = _selectedDayTransactions[index];
        return ListTile(
          onTap: () => _openEditTransaction(tx),
          leading: Icon(tx['icon'], color: tx['color'], size: 32),
          title: Text(tx['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          trailing: Text(
            '${tx['amount'] == 0 ? '0đ' : NumberFormat('#,###').format(tx['amount']) + 'đ'}',
            style: TextStyle(
              fontSize: 16,
              color: tx['amount'] == 0 ? Colors.white : (tx['isIncome'] ? Colors.blue : Colors.white),
            ),
          ),
        );
      },
    );
  }
}
