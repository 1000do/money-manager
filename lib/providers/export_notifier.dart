import 'dart:io';
import 'package:money_manager/providers/account_notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/export_service.dart';
import 'Transaction_notifier.dart'; // Để cập nhật lại danh sách giao dịch

part 'export_notifier.g.dart';

@riverpod
class ExportNotifier extends _$ExportNotifier {
  final ExportService _service = ExportService();

  @override
  Future<List<File>> build() async {
    // Tự động lấy danh sách file khi khởi tạo
    return await _service.getBackupFiles();
  }

  // Hàm tạo bản lưu mới
  Future<void> createBackup() async {
    await _service.createBackup();
    ref.invalidateSelf(); // Làm mới danh sách file trên UI
  }

  // Hàm tải file từ máy lên
  Future<void> importBackup() async {
    final success = await _service.importBackup();
    if (success) {
      ref.invalidateSelf(); // Làm mới danh sách file trên UI
    }
  }

  // Hàm xóa bản lưu
  Future<void> deleteBackup(String path) async {
    await _service.deleteBackup(path);
    ref.invalidateSelf(); // Làm mới danh sách file trên UI
  }

  // Hàm quan trọng: Khôi phục/Nhập dữ liệu từ CSV
  Future<void> restoreBackup(String path) async {
    final account = await ref.read(accountProvider.future);
    if (account == null || account.accountId == null){
      return;
    }
    final accountId = account.accountId ?? 0;
    state = const AsyncLoading();
    try {

      await _service.restoreBackup(path, accountId);

      // ĐÂY LÀ CHỖ GIẢI QUYẾT VẤN ĐỀ CỦA BẠN:
      // Sau khi thêm transaction vào DB, ta báo cho TransactionProvider tải lại dữ liệu
      ref.invalidate(transactionProvider);

      // Đợi cho đến khi transactionProvider tải xong để UI đồng bộ
      await ref.read(transactionProvider.future);

      ref.invalidateSelf();
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}