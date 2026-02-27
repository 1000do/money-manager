import 'package:flutter/material.dart';

class BasicSettingsScreen extends StatelessWidget {
  const BasicSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt cơ bản'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          // Khối 1: Các cài đặt tính năng
          Container(
            color: const Color(0xFF1E1E1E),
            child: Column(
              children: [
                _buildMenuItem(
                  icon: Icons.event_repeat,
                  title: 'Chi phí cố định theo định kì',
                  onTap: () {
                    // Chuyển đến màn hình Chi phí định kì
                  },
                ),
                const Divider(height: 1, color: Colors.white12),
                _buildMenuItem(
                  icon: Icons.grid_view, // Hoặc Icons.category
                  title: 'Thêm danh mục',
                  onTap: () {
                    // Chuyển đến màn hình Quản lý danh mục
                  },
                ),
                const Divider(height: 1, color: Colors.white12),
                _buildMenuItem(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Thiết lập số dư ban đầu',
                  onTap: () {
                    // Chuyển đến màn hình Thiết lập số dư
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Khối 2: Danger Zone (Xóa dữ liệu)
          Container(
            color: const Color(0xFF1E1E1E),
            child: _buildMenuItem(
              icon: Icons.delete_forever,
              title: 'Xóa tất cả dữ liệu',
              textColor: Colors.redAccent,
              iconColor: Colors.redAccent,
              onTap: () => _showDeleteAllDialog(context),
            ),
          ),
        ],
      ),
    );
  }

  // Widget hỗ trợ tạo từng dòng menu
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    Color textColor = Colors.white,
    Color iconColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontSize: 16),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
    );
  }

  // Dialog xác nhận Xóa toàn bộ dữ liệu
  void _showDeleteAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text('Xóa tất cả dữ liệu', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Hành động này không thể hoàn tác. Toàn bộ dữ liệu thu chi, danh mục và cài đặt của bạn sẽ bị xóa vĩnh viễn.\n\nBạn có chắc chắn muốn tiếp tục?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              // TODO: Thêm logic Riverpod/SharedPreferences để xóa dữ liệu tại đây
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã xóa tất cả dữ liệu')),
              );
            },
            child: const Text('Xóa dữ liệu', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
