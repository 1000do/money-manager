import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import '../../providers/export_notifier.dart';
import '../../providers/Transaction_notifier.dart'; // THÊM DÒNG NÀY
import '../../providers/notification_notifier.dart';
import '../../services/export_service.dart'; // ĐẢM BẢO CÓ DÒNG NÀY

class StorageManagementScreen extends ConsumerStatefulWidget {
  const StorageManagementScreen({super.key});

  @override
  ConsumerState<StorageManagementScreen> createState() => _StorageManagementScreenState();
}

class _StorageManagementScreenState extends ConsumerState<StorageManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;


    // Lắng nghe dữ liệu từ Provider
    final backupsAsync = ref.watch(exportProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Màu nền tối đồng bộ
      appBar: AppBar(
        title: const Text("Quản lý sao lưu"),
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Expanded(
            child: backupsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Lỗi: $err')),
              data: (backups) {
                if (backups.isEmpty) {
                  return const Center(
                    child: Text("Chưa có bản lưu nào", style: TextStyle(color: Colors.white54)),
                  );
                }
                return ListView.builder(
                  itemCount: backups.length,
                  itemBuilder: (context, index) {
                    return _buildBackupCard(backups[index], index);
                  },
                );
              },
            ),
          ),

          //Giãn cách dòng để đảm bảo floatingActionButtons không hiển thị đè lên danh sách
          SizedBox(height: screenSize.height * 0.2)
        ],
      ),
      floatingActionButton:Column(
        mainAxisSize: MainAxisSize.min,
        spacing: screenSize.height * 0.01,
        children: [
          // Tìm đến hàng khoảng 65
          SizedBox(            height: screenSize.height * 0.07,
            child: FloatingActionButton(
              heroTag: 'fab_backup', // Sửa lại heroTag cho chuẩn
              onPressed: () async {
                // 1. Lấy toàn bộ danh sách giao dịch
                final transactions = ref.read(transactionProvider).value ?? [];

                if (transactions.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Không có dữ liệu để xuất"))
                  );
                  return;
                }

                // 2. Gọi hàm xuất CSV tổng hợp (xuất tất cả thay vì theo tháng)
                final result = await ExportService().exportTransactionsToCsv(
                    transactions,
                    "bao_cao_tong_hop_${DateFormat('dd_MM_yyyy').format(DateTime.now())}"
                );

                // 3. Hiện thông báo Popup đứng yên đến khi bấm X
                if (result.status == ShareResultStatus.success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Lưu thành công qua: ${result.raw}"),
                      backgroundColor: Colors.green,
                      duration: const Duration(seconds: 10),
                      dismissDirection: DismissDirection.horizontal,
                    ),
                  );
                }
              },
              tooltip: 'Sao lưu dữ liệu', // Đổi tooltip cho đúng chức năng mới
              backgroundColor: Colors.green,
              child: const Icon(Icons.cloud_upload), // Giữ icon đám mây
            ),
          ),

          SizedBox(
            height: screenSize.height * 0.07,
            child: FloatingActionButton(
              heroTag: 'fab_restore',
              onPressed: (){
                ref.read(exportProvider.notifier).importBackup();
            },
            tooltip: 'Khôi phục dữ liệu từ bản sao lưu',
            backgroundColor: Colors.blueAccent,
            child: Icon(Icons.restore),
                ),
          ),
        ],
      )
    );
  }

  Widget _buildBackupCard(File file, int index) {
    final stats = file.statSync();
    final dateStr = DateFormat('HH:mm:ss - dd/MM/yyyy').format(stats.changed);
    final sizeStr = "${(stats.size / 1024).toStringAsFixed(2)} KB";
    final fileName = p.basename(file.path);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: const Color(0xFF1E1E1E), // Màu card đồng bộ với Settings Section
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description, color: Colors.blueAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                fileName.contains('backup') ? "Bản sao lưu #${index + 1}" : "File nhập từ máy",
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text("Lần cuối lưu: $dateStr", style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text("Dung lượng: $sizeStr", style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 16),
          Row(
            children: [
              _actionButton("Tiếp tục", Colors.green, () => _confirmRestore(file.path)),
              const SizedBox(width: 8),
              // _actionButton("Tải xuống", Colors.blue, () async {
              //   await Share.shareXFiles([XFile(file.path)]);
              // }),
              const SizedBox(width: 8),
              _actionButton("Xóa", Colors.redAccent, () => _confirmDelete(file.path)),
            ],
          )
        ],
      ),
    );
  }

  Widget _actionButton(String text, Color color, VoidCallback onTap) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        onPressed: onTap,
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ),
    );
  }


  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF1E1E1E),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text("Tải bản lưu lên"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                minimumSize: const Size(0, 50),
              ),
              onPressed: () => ref.read(exportProvider.notifier).importBackup(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_to_photos),
              label: const Text("Tạo bản lưu mới"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(0, 50),
              ),
              onPressed: () => ref.read(exportProvider.notifier).createBackup(),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRestore(String path) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text("Khôi phục dữ liệu?", style: TextStyle(color: Colors.white)),
        content: const Text("Toàn bộ giao dịch hiện tại sẽ được cập nhật từ file này. Bạn có chắc chắn không?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(exportProvider.notifier).restoreBackup(path, 1); // accountId mặc định là 1
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Đã khôi phục và đồng bộ dữ liệu thành công!")),
                );
              Future.microtask((){
                if (mounted) ref.read(notificationProvider.notifier).checkAndFire(context);
              });

              }
            },
            child: const Text("Đồng ý", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String path) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text("Xóa bản lưu?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(exportProvider.notifier).deleteBackup(path);
            },
            child: const Text("Xóa", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}