import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../Models/Transaction.dart';

class ExportService {
  // Hàm xuất danh sách giao dịch ra file CSV và chia sẻ
  Future<void> exportTransactionsToCsv(List<Transaction> transactions, String fileName) async {
    // 1. Tiêu đề cột
    List<List<dynamic>> rows = [];
    rows.add(["Ngay", "Hang muc", "Loai", "So tien", "Ghi chu"]);

    // 2. Chuyển đổi dữ liệu
    for (var t in transactions) {
      rows.add([
        t.transactionDate ?? "",
        t.categoryName ?? "",
        t.transactionType == 'income' ? 'Thu nhap' : 'Chi tieu',
        t.amount,
        t.note ?? "",
      ]);
    }

    // 3. Tạo chuỗi CSV
    String csvData = const ListToCsvConverter().convert(rows);

    // 4. Lưu và chia sẻ
    final directory = await getTemporaryDirectory();
    final String path = "${directory.path}/$fileName.csv";
    final File file = File(path);
    await file.writeAsString(csvData);

    await Share.shareXFiles([XFile(path)], text: 'Bao cao chi tieu');
  }
}