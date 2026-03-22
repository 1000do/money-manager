import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:share_plus/share_plus.dart';

// === ĐẢM BẢO ĐÚNG PACKAGE NAME CỦA BẠN ===
import 'package:money_manager/providers/Transaction_notifier.dart';
import 'category_detail_screen.dart';
import 'package:money_manager/services/export_service.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  // State quản lý thời gian
  DateTime _focusedMonth = DateTime.now();
  DateTimeRange? _selectedDateRange;
  bool _isCustomRange = false;

  bool _isExpenseTab = true; // Tab Chi tiêu hoặc Thu nhập

  // Hàm mở bộ chọn khoảng ngày (Calendar)
  Future<void> _showCalendarPicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      initialDateRange: _selectedDateRange ??
          DateTimeRange(
            start: DateTime(_focusedMonth.year, _focusedMonth.month, 1),
            end: DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0),
          ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blueAccent,
              onPrimary: Colors.white,
              surface: const Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.blueAccent),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
        _isCustomRange = true;
      });
    }
  }

  // Hàm để quay lại xem theo tháng hiện tại
  void _resetToCurrentMonth() {
    setState(() {
      _focusedMonth = DateTime.now();
      _isCustomRange = false;
      _selectedDateRange = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Riverpod generator tạo ra 'transactionProvider'
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo'),
        actions: [
          // // Nút xuất file CSV dựa trên dữ liệu đang hiển thị
          // transactionsAsync.when(
          //   data: (allTransactions) {
          //     return IconButton(
          //       icon: const Icon(Icons.output),
          //       onPressed: () async {
          //         // Logic lọc dữ liệu để xuất
          //         final toExport = allTransactions.where((t) {
          //           if (t.transactionDate == null) return false;
          //           try {
          //             final date = DateTime.parse(t.transactionDate!);
          //             if (_isCustomRange && _selectedDateRange != null) {
          //               final start = DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day);
          //               final end = DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day, 23, 59, 59);
          //               return date.isAfter(start.subtract(const Duration(seconds: 1))) && date.isBefore(end);
          //             }
          //             return date.month == _focusedMonth.month && date.year == _focusedMonth.year;
          //           } catch (_) {
          //             return false;
          //           }
          //         }).toList();
          //
          //         if (toExport.isEmpty) {
          //           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Không có dữ liệu để xuất")));
          //           return;
          //         }
          //
          //         // Gọi hàm xuất file và nhận kết quả
          //         final result = await ExportService().exportTransactionsToCsv(
          //             toExport,
          //             _isCustomRange ? "bao_cao_tuy_chon" : "bao_cao_thang_${_focusedMonth.month}_${_focusedMonth.year}"
          //         );
          //
          //         // HIỂN THỊ POPUP THÔNG BÁO (Hiện cho đến khi bấm X)
          //         if (result.status == ShareResultStatus.success && context.mounted) {
          //           ScaffoldMessenger.of(context).showSnackBar(
          //             SnackBar(
          //               content: Text("Lưu thành công qua: ${result.raw}"),
          //               backgroundColor: Colors.green,
          //               duration: const Duration(seconds: 5), // Giữ popup đứng yên
          //               dismissDirection: DismissDirection.horizontal,
          //               // action: SnackBarAction(
          //               //   label: 'X',
          //               //   textColor: Colors.white,
          //               //   onPressed: () {
          //               //     ScaffoldMessenger.of(context).hideCurrentSnackBar();
          //               //   },
          //               // ),
          //             ),
          //           );
          //         }
          //       },
          //     );
          //   },
          //   loading: () => const SizedBox(),
          //   error: (_, __) => const SizedBox(),
          // ),

          if (_isCustomRange)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.orangeAccent),
              onPressed: _resetToCurrentMonth,
            ),
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _showCalendarPicker,
          ),
        ],
      ),
      body: transactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Lỗi: $err')),
        data: (allTransactions) {
          // --- LOGIC LỌC DỮ LIỆU ---
          final filteredTransactions = allTransactions.where((t) {
            if (t.transactionDate == null) return false;
            try {
              final date = DateTime.parse(t.transactionDate!);
              if (_isCustomRange && _selectedDateRange != null) {
                final start = DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day);
                final end = DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day, 23, 59, 59);
                return date.isAfter(start.subtract(const Duration(seconds: 1))) && date.isBefore(end);
              } else {
                return date.month == _focusedMonth.month && date.year == _focusedMonth.year;
              }
            } catch (_) {
              return false;
            }
          }).toList();

          // --- TÍNH TOÁN TỔNG HỢP ---
          double totalIncome = 0;
          double totalExpense = 0;
          Map<String, Map<String, dynamic>> categoryMap = {};

          for (var t in filteredTransactions) {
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

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildTimeSelector(),
                _buildSummaryGrid(totalIncome, totalExpense),
                const SizedBox(height: 16),
                _buildTabSelector(),
                _buildPieChart(categoryList),
                _buildCategoryList(categoryList),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSelector() {
    String label = "";
    if (_isCustomRange && _selectedDateRange != null) {
      final f = DateFormat('dd/MM/yyyy');
      label = "${f.format(_selectedDateRange!.start)} - ${f.format(_selectedDateRange!.end)}";
    } else {
      label = "Tháng ${DateFormat('MM/yyyy').format(_focusedMonth)}";
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: InkWell(
        onTap: _showCalendarPicker,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C2C),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _isCustomRange ? Colors.blueAccent : Colors.transparent, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_today, size: 20, color: _isCustomRange ? Colors.blueAccent : Colors.white70),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _isCustomRange ? Colors.blueAccent : Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_drop_down, color: Colors.white54),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(double income, double expense) {
    final net = income - expense;
    final fmt = NumberFormat('#,###');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryItem("Chi tiêu", "-${fmt.format(expense)}đ", Colors.redAccent),
                _buildSummaryItem("Thu nhập", "+${fmt.format(income)}đ", Colors.blueAccent),
              ],
            ),
            const Divider(height: 32, color: Colors.white12),
            const Text("Thu chi thực tế", style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              "${net >= 0 ? '+' : ''}${fmt.format(net)}đ",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: net >= 0 ? Colors.white : Colors.redAccent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTabSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _tabButton("Chi tiêu", _isExpenseTab, () => setState(() => _isExpenseTab = true)),
          _tabButton("Thu nhập", !_isExpenseTab, () => setState(() => _isExpenseTab = false)),
        ],
      ),
    );
  }

  Widget _tabButton(String title, bool active, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: active ? Colors.blueAccent : Colors.transparent, width: 3)),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(color: active ? Colors.blueAccent : Colors.white54, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart(List<Map<String, dynamic>> list) {
    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(vertical: 24),
      child: list.isEmpty
          ? const Center(child: Text("Không có dữ liệu", style: TextStyle(color: Colors.white38)))
          : PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 60,
          sections: list.map((cat) {
            return PieChartSectionData(
              color: cat['color'],
              value: cat['amount'].toDouble(),
              title: '${cat['percent']}%',
              radius: 50,
              titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCategoryList(List<Map<String, dynamic>> list) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final cat = list[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              // SỬA: Dùng withValues thay cho withOpacity để tránh warning
              color: (cat['color'] as Color).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(cat['icon'], color: cat['color'], size: 24),
          ),
          title: Text(cat['name'], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${NumberFormat('#,###').format(cat['amount'])}đ', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text('${cat['percent']}%', style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
          onTap: () {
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