import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../Models/Transaction.dart';
import '../../providers/Transaction_notifier.dart';
import '../input/transaction_form.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + offset, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Lịch', style: TextStyle(color: Colors.white)),
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          final monthlyData = _processTransactions(transactions);
          return SingleChildScrollView(
            child: Column(
              children: [
                _buildMonthSelector(),
                _buildDaysOfWeek(),
                _buildCalendarGrid(monthlyData),
                _buildSummaryBlock(monthlyData),
                const Divider(height: 1, color: Colors.white24),
                _buildSelectedDayHeader(monthlyData),
                _buildTransactionList(transactions),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Lỗi: $e')),
      ),
    );
  }

  // Xử lý dữ liệu từ database để nhóm theo ngày
  Map<String, Map<String, double>> _processTransactions(List<Transaction> transactions) {
    Map<String, Map<String, double>> summary = {};
    for (var tx in transactions) {
      if (tx.transactionDate == null) continue;
      String dateKey = tx.transactionDate!;
      summary.putIfAbsent(dateKey, () => {'income': 0, 'expense': 0});
      if (tx.transactionType == 'income') {
        summary[dateKey]!['income'] = (summary[dateKey]!['income'] ?? 0) + tx.amount;
      } else {
        summary[dateKey]!['expense'] = (summary[dateKey]!['expense'] ?? 0) + tx.amount;
      }
    }
    return summary;
  }

  Widget _buildMonthSelector() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFF2C2C2C), borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(icon: const Icon(Icons.chevron_left, color: Colors.white), onPressed: () => _changeMonth(-1)),
            Text(DateFormat('MM/yyyy').format(_focusedMonth), 
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.chevron_right, color: Colors.white), onPressed: () => _changeMonth(1)),
          ],
        ),
      ),
    );
  }

  Widget _buildDaysOfWeek() {
    final days = ['T.2', 'T.3', 'T.4', 'T.5', 'T.6', 'T.7', 'CN'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: days.map((day) => Text(day, style: TextStyle(
        color: day == 'CN' ? Colors.red : (day == 'T.7' ? Colors.blue : Colors.grey),
        fontWeight: FontWeight.bold
      ))).toList(),
    );
  }

  Widget _buildCalendarGrid(Map<String, Map<String, double>> monthlyData) {
    int daysInMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    int firstWeekday = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday;
    int totalCells = daysInMonth + (firstWeekday - 1);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1.0),
      itemCount: ((totalCells / 7).ceil()) * 7,
      itemBuilder: (context, index) {
        if (index < firstWeekday - 1 || index >= totalCells) return Container();
        
        DateTime date = DateTime(_focusedMonth.year, _focusedMonth.month, index - firstWeekday + 2);
        String dateKey = DateFormat('yyyy-MM-dd').format(date);
        bool isSelected = DateFormat('yyyy-MM-dd').format(_selectedDate) == dateKey;
        final dayData = monthlyData[dateKey];

        return GestureDetector(
          onTap: () => setState(() => _selectedDate = date),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue.withOpacity(0.3) : Colors.transparent,
              border: Border.all(color: Colors.white12, width: 0.5),
            ),
            child: Column(
              children: [
                Text('${date.day}', style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 12)),
                if (dayData != null) ...[
                  if (dayData['income']! > 0) Text('${(dayData['income']!/1000).toInt()}k', 
                    style: const TextStyle(color: Colors.green, fontSize: 9)),
                  if (dayData['expense']! > 0) Text('${(dayData['expense']!/1000).toInt()}k', 
                    style: const TextStyle(color: Colors.red, fontSize: 9)),
                ]
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryBlock(Map<String, Map<String, double>> monthlyData) {
    double totalIncome = 0;
    double totalExpense = 0;
    monthlyData.forEach((key, value) {
      if (key.startsWith(DateFormat('yyyy-MM').format(_focusedMonth))) {
        totalIncome += value['income'] ?? 0;
        totalExpense += value['expense'] ?? 0;
      }
    });

    final fmt = NumberFormat("#,###", "vi_VN");
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Thu', '${fmt.format(totalIncome)}đ', Colors.green),
          _buildSummaryItem('Chi', '${fmt.format(totalExpense)}đ', Colors.red),
          _buildSummaryItem('Tổng', '${fmt.format(totalIncome - totalExpense)}đ', Colors.blue),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(children: [
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _buildSelectedDayHeader(Map<String, Map<String, double>> monthlyData) {
    String dateKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final dayData = monthlyData[dateKey] ?? {'income': 0, 'expense': 0};
    final fmt = NumberFormat("#,###", "vi_VN");
    return ListTile(
      title: Text(DateFormat('dd/MM/yyyy').format(_selectedDate), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      trailing: Text('Chênh lệch: ${fmt.format(dayData['income']! - dayData['expense']!)}đ', 
        style: const TextStyle(color: Colors.white70)),
    );
  }

  Widget _buildTransactionList(List<Transaction> transactions) {
    String selectedDateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final dayTransactions = transactions.where((t) => t.transactionDate == selectedDateStr).toList();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: dayTransactions.length,
      itemBuilder: (context, index) {
        final tx = dayTransactions[index];
        final isIncome = tx.transactionType == 'income';
        return ListTile(
          onTap: () => _openEditForm(context, tx),
          leading: Icon(IconData(tx.categoryIcon ?? Icons.category.codePoint, fontFamily: 'MaterialIcons'), color: isIncome ? Colors.green : Colors.red),
          title: Text(tx.categoryName ?? '', style: const TextStyle(color: Colors.white)),
          subtitle: Text(tx.note ?? '', style: const TextStyle(color: Colors.grey)),
          trailing: Text('${isIncome ? '+' : '-'}${NumberFormat("#,###").format(tx.amount)}đ', 
            style: TextStyle(color: isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
        );
      },
    );
  }

  void _openEditForm(BuildContext context, Transaction transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.9,
        child: TransactionForm(
          isIncome: transaction.transactionType == 'income',
          isEditMode: true,
          initialTransaction: transaction,
        ),
      ),
    );
  }
}
