import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../DAO/CategoryDAO.dart';
import '../DAO/TransactionDAO.dart';
import '../Models/Transaction.dart';

class ExportService {
  // 1. Xuất giao dịch ra file CSV (Trả về ShareResult để hiển thị thông báo lưu thành công)
  Future<ShareResult> exportTransactionsToCsv(List<Transaction> transactions, String fileName) async {
    List<List<dynamic>> rows = [];

    // Tiêu đề cột (không dấu để tránh lỗi font khi mở bằng Excel trên máy tính)
    rows.add(["Ngay", "Hang muc", "Loai", "So tien", "Ghi chu"]);

    for (var t in transactions) {
      rows.add([
        t.transactionDate ?? "",
        t.categoryName ?? "",
        t.transactionType == 'income' ? 'Thu nhap' : 'Chi tieu',
        t.amount,
        t.note ?? ""
      ]);
    }

    // Chuyển đổi dữ liệu sang định dạng CSV
    String csvData = const ListToCsvConverter().convert(rows);

    // Lưu vào thư mục tạm của hệ thống
    final directory = await getTemporaryDirectory();
    final String filePath = p.join(directory.path, "$fileName.csv");
    final File file = File(filePath);
    await file.writeAsString(csvData);

    // Mở bảng chia sẻ và trả về kết quả tương tác của người dùng
    return await Share.shareXFiles([XFile(filePath)], text: 'Báo cáo chi tiêu');
  }

  // 2. Tạo bản sao lưu (Backup) từ Database hiện tại của App
  Future<void> createBackup() async {
    final dbPath = await getDatabasesPath();
    final String currentDbPath = p.join(dbPath, 'expense_management.db');

    // Tạo thư mục 'backups' trong thư mục tài liệu của App
    final appDocDir = await getApplicationDocumentsDirectory();
    final String backupDir = p.join(appDocDir.path, 'backups');
    await Directory(backupDir).create(recursive: true);

    // Đặt tên file kèm theo ngày giờ để phân biệt các bản lưu
    String timestamp = DateFormat('yyyy-MM-dd_HH-mm-ss').format(DateTime.now());
    String backupPath = p.join(backupDir, 'backup_$timestamp.db');

    // Copy file database hiện tại sang vị trí mới
    await File(currentDbPath).copy(backupPath);
  }

  // 3. Tải bản lưu trữ từ máy vào App (Import file .db từ điện thoại)
  Future<bool> importBackup() async {
    // Mở trình chọn file của hệ thống
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result != null && result.files.single.path != null) {
      File file = File(result.files.single.path!);

      final appDocDir = await getApplicationDocumentsDirectory();
      final String backupDir = p.join(appDocDir.path, 'backups');
      await Directory(backupDir).create(recursive: true);

      // Lưu file vừa chọn vào thư mục backups của App
      String fileName = "imported_${p.basename(file.path)}";
      print(fileName);
      await file.copy(p.join(backupDir, fileName));
      print(p.join(backupDir, fileName));
      return true;
    }
    return false;
  }

  // 4. Lấy danh sách các file backup đã lưu trong máy
  Future<List<File>> getBackupFiles() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final String backupDir = p.join(appDocDir.path, 'backups');
    final dir = Directory(backupDir);

    if (!await dir.exists()) return [];

    // Lấy danh sách file, chỉ lọc file .db và sắp xếp cái mới nhất lên đầu
    return dir.listSync()
        .whereType<File>()
        // .where((f) => f.path.endsWith('.db'))
        .where((f) => f.path.endsWith('.csv'))
        .toList()
      ..sort((a, b) => b.path.compareTo(a.path));
  }

  // 5. Khôi phục dữ liệu (Restore) từ một file backup được chọn
  // === TRONG ExportService ===
  Future<void> restoreBackup(String backupPath, int accountId) async {
    final File file = File(backupPath);
    final String csvString = await file.readAsString();

    List<List<dynamic>> rows = const CsvToListConverter().convert(csvString);
    if (rows.isEmpty) return;

    rows.removeAt(0); // Bỏ tiêu đề

    final transactionDAO = TransactionDAO();

    // === BƯỚC MỚI: XÓA TOÀN BỘ DỮ LIỆU CŨ TRƯỚC KHI GHI ĐÈ ===
    await transactionDAO.deleteAllTransactions(accountId);
    // =======================================================

    final categoryDAO = CategoryDAO();
    final allCategories = await categoryDAO.getAllCategories();

    for (var row in rows) {
      if (row.length < 5) continue;

      String date = row[0].toString();
      String categoryName = row[1].toString();
      String typeStr = row[2].toString();
      double amount = double.tryParse(row[3].toString()) ?? 0.0;
      String note = row[4].toString();

      // Tìm CategoryID dựa trên tên (categoryName)
      int? categoryId;
      try {
        categoryId = allCategories.firstWhere((c) => c.categoryName == categoryName).categoryId;
      } catch (e) {
        // Nếu không tìm thấy category trong máy, có thể tạo mới hoặc gán vào một ID mặc định
        categoryId = 1;
      }

      // 3. Tạo đối tượng Transaction
      Transaction tx = Transaction(
        accountId: accountId,
        categoryId: categoryId!,
        transactionType: typeStr == 'Thu nhap' ? 'income' : 'expense',
        amount: amount,
        note: note,
        transactionDate: date,
      );

      // 4. Insert vào Database qua DAO
      await transactionDAO.insertTransaction(tx);
    }
  }

  // 6. Xóa vĩnh viễn một bản sao lưu
  Future<void> deleteBackup(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}