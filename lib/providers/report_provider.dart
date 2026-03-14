import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'Transaction_notifier.dart';
import '../Models/Transaction.dart';

part 'report_provider.g.dart';

@riverpod
class ReportNotifier extends _$ReportNotifier {
  @override
  void build() {} // Không cần lưu state phức tạp ở đây

  // 1. Hàm tính tổng Thu/Chi theo tháng từ danh sách giao dịch có sẵn
  Map<String, double> getMonthlySummary(List<Transaction> allTransactions, int month, int year) {
    double income = 0;
    double expense = 0;

    // Lọc các giao dịch thuộc đúng tháng và năm yêu cầu
    final filtered = allTransactions.where((t) {
      if (t.transactionDate == null) return false;
      DateTime date = DateTime.parse(t.transactionDate!);
      return date.month == month && date.year == year;
    });

    for (var t in filtered) {
      if (t.transactionType == 'income') {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    return {'income': income, 'expense': expense};
  }

  // 2. Hàm gom nhóm theo hạng mục (Category) để vẽ biểu đồ
  List<Map<String, dynamic>> getCategoryData(
      List<Transaction> allTransactions,
      int month,
      int year,
      String type // 'income' hoặc 'expense'
      ) {
    Map<String, Map<String, dynamic>> groupedData = {};

    final filtered = allTransactions.where((t) {
      if (t.transactionDate == null) return false;
      DateTime date = DateTime.parse(t.transactionDate!);
      return date.month == month && date.year == year && t.transactionType == type;
    });

    for (var t in filtered) {
      String key = t.categoryName ?? 'Khác';
      if (groupedData.containsKey(key)) {
        groupedData[key]!['total_amount'] += t.amount;
      } else {
        groupedData[key] = {
          'category_name': key,
          'category_icon': t.categoryIcon,
          'total_amount': t.amount,
        };
      }
    }

    // Chuyển từ Map sang List và sắp xếp giảm dần theo số tiền
    var result = groupedData.values.toList();
    result.sort((a, b) => b['total_amount'].compareTo(a['total_amount']));
    return result;
  }
}