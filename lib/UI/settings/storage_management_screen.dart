import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';import '../../providers/export_notifier.dart';
import '../../services/export_service.dart';

class StorageManagementScreen extends ConsumerStatefulWidget {
  const StorageManagementScreen({super.key});
  @override
  ConsumerState<StorageManagementScreen> createState() => _StorageManagementScreenState();
}

class _StorageManagementScreenState extends ConsumerState<StorageManagementScreen> {
  final ExportService _exportService = ExportService();
  List<File> _backups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  Future<void> _refreshList() async {
    setState(() => _isLoading = true);
    final files = await _exportService.getBackupFiles();
    setState(() {
      _backups = files;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final backupsAsync = ref.watch(exportProvider);
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Quản Lý Lưu Trữ", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          _buildStorageHeader(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
                : _backups.isEmpty
                ? const Center(child: Text("Chưa có bản lưu nào", style: TextStyle(color: Colors.white24)))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _backups.length,
              itemBuilder: (context, index) => _buildBackupCard(_backups[index], index),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildStorageHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white10)),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Đã sử dụng: 683.48 KB / 111.22 GB", style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text("Còn lại: 111.22 GB", style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          const LinearProgressIndicator(value: 0.01, backgroundColor: Colors.white10, color: Color(0xFFD4AF37)),
          const SizedBox(height: 10),
          const Text("Dữ liệu được lưu trữ trực tiếp trên bộ nhớ máy của bạn.", style: TextStyle(color: Colors.white38, fontSize: 11, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildBackupCard(File file, int index) {
    final stats = file.statSync();
    final dateStr = DateFormat('HH:mm:ss - dd/MM/yyyy').format(stats.changed);
    final sizeStr = "${(stats.size / 1024).toStringAsFixed(2)} KB";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.white10))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Kiếm Vực Thần Đế", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 18, fontWeight: FontWeight.bold)),
          const Text("Nhân vật: Trương Phàm", style: TextStyle(color: Colors.white70, fontSize: 13)),
          Text("Lần cuối lưu: $dateStr", style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text("Dung lượng: $sizeStr", style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 15),
          Row(
            children: [
              _btn("Tiếp tục", Colors.green, () => _confirmRestore(file.path)),
              const SizedBox(width: 8),
              _btn("Tải Xuống", Colors.blue, () async {
                final result = await Share.shareXFiles([XFile(file.path)]);
                if (result.status == ShareResultStatus.success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Đã tải xuống thành công qua: ${result.raw}"), backgroundColor: Colors.blue)
                  );
                }
              }),
              const SizedBox(width: 8),
              _btnOutline("Xóa", Colors.red, () => _confirmDelete(file.path)),
            ],
          )
        ],
      ),
    );
  }

  Widget _btn(String text, Color color, VoidCallback onTap) {
    return Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: color, padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))), onPressed: onTap, child: Text(text, style: const TextStyle(fontSize: 11, color: Colors.white))));
  }

  Widget _btnOutline(String text, Color color, VoidCallback onTap) {
    return Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(side: BorderSide(color: color), padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))), onPressed: onTap, child: Text(text, style: TextStyle(fontSize: 11, color: color))));
  }

  Widget _buildBottomActions() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), minimumSize: const Size(0, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              onPressed: () async {
                bool success = await _exportService.importBackup();
                if (success) {
                  _refreshList();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã tải bản lưu lên máy thành công!")));
                }
              },
              child: const Text("Tải Bản Lưu Trữ Lên", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white24), minimumSize: const Size(0, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              onPressed: () => Navigator.pop(context),
              child: const Text("Đóng", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRestore(String path) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF2C2C2C),
      title: const Text("Khôi phục?", style: TextStyle(color: Colors.white)),
      content: const Text("Dữ liệu hiện tại sẽ bị thay thế. Bạn có chắc chắn không?", style: TextStyle(color: Colors.white70)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
        // Trong hàm _confirmRestore
        TextButton(
            onPressed: () async {
              await ref.read(exportProvider.notifier).restoreBackup(path, 1);
              Navigator.pop(ctx);

              // Cực kỳ quan trọng: Invalidate Provider để UI tự động tải lại dữ liệu mới nhập từ CSV
              // (Nếu bạn đang dùng Riverpod ở màn hình chính)
              // ref.invalidate(transactionProvider);

              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Đã nhập dữ liệu từ CSV thành công!"))
              );
            },
            child: const Text("Đồng ý", style: TextStyle(color: Colors.green))
        ),
      ],
    ));
  }

  void _confirmDelete(String path) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF2C2C2C),
      title: const Text("Xóa bản lưu?", style: TextStyle(color: Colors.white)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
        TextButton(onPressed: () async {
          await _exportService.deleteBackup(path);
          Navigator.pop(ctx);
          _refreshList();
        }, child: const Text("Xóa", style: TextStyle(color: Colors.red))),
      ],
    ));
  }
}