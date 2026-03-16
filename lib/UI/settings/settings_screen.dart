import 'package:flutter/material.dart';
import 'package:money_manager/UI/settings/expense_record_screen.dart';
import 'package:money_manager/UI/settings/yearly_category_report_screen.dart';
import 'package:money_manager/UI/settings/yearly_report_screen.dart';

import 'all_time_category_report_screen.dart';
import 'all_time_report_screen.dart';
import 'basic_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Khác'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          // --- Khối 1: Cài đặt & Premium ---
          _buildSection([
            _buildMenuItem(
              icon: Icons.settings,
              title: 'Cài đặt cơ bản',
              onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const BasicSettingsScreen()));
              },
            ),
            const Divider(height: 1, color: Colors.white12),
            _buildMenuItem(
              icon: Icons.star_border,
              title: 'Dịch vụ Premium (Không có quảng cáo, v.v.)',
              onTap: () {},
            ),
            const Divider(height: 1, color: Colors.white12),
            _buildMenuItem(
              icon: Icons.color_lens_outlined,
              title: 'Thay đổi màu chủ đề',
              trailingText: 'Monotone Black',
              onTap: () {},
            ),
            const Divider(height: 1, color: Colors.white12),
            _buildMenuItem(
              icon: Icons.warning_amber,
              title: 'Đặt hạn mức chi tiêu',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ExpenseRecordScreen()));
              },
            ),
          ]),

          const SizedBox(height: 16),

          // --- Khối 2: 4 loại Báo cáo ---
          _buildSection([
            _buildMenuItem(
              icon: Icons.bar_chart,
              title: 'Báo cáo trong năm',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const YearlyReportScreen()));
              },
            ),
            const Divider(height: 1, color: Colors.white12),
            _buildMenuItem(
              icon: Icons.pie_chart_outline,
              title: 'Báo cáo danh mục trong năm',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const YearlyCategoryReportScreen()));
              },
            ),
            const Divider(height: 1, color: Colors.white12),
            _buildMenuItem(
              icon: Icons.insert_chart_outlined,
              title: 'Báo cáo toàn kì',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AllTimeReportScreen()));
              },
            ),
            const Divider(height: 1, color: Colors.white12),
            _buildMenuItem(
              icon: Icons.donut_large,
              title: 'Báo cáo danh mục toàn kì',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AllTimeCategoryReportScreen()));
              },
            ),
          ]),
          const SizedBox(height: 16),

          // --- Khối 3: Dữ liệu & Hệ thống ---
          _buildSection([
            _buildMenuItem(
              icon: Icons.file_download_outlined,
              title: 'Đầu ra dữ liệu',
              onTap: () {},
            ),
            const Divider(height: 1, color: Colors.white12),
            _buildMenuItem(
              icon: Icons.save_alt,
              title: 'Sao lưu dữ liệu',
              onTap: () {},
            ),
          ]),

          const SizedBox(height: 16),

          // --- Khối 4: Trợ giúp & Đăng xuất ---
          _buildSection([
            _buildMenuItem(
              icon: Icons.help_outline,
              title: 'Trợ giúp',
              onTap: () {},
            ),
            const Divider(height: 1, color: Colors.white12),
            _buildMenuItem(
              icon: Icons.info_outline,
              title: 'Thông tin ứng dụng',
              onTap: () {},
            ),
            const Divider(height: 1, color: Colors.white12),
            // Nút Đăng xuất màu đỏ
            _buildMenuItem(
              icon: Icons.logout,
              title: 'Đăng xuất',
              iconColor: Colors.redAccent,
              textColor: Colors.redAccent,
              onTap: () {
                _showLogoutDialog(context);
              },
            ),
          ]),

          const SizedBox(height: 32), // Khoảng trống dưới cùng
        ],
      ),
    );
  }

  // Widget hỗ trợ tạo khung nền xám cho các nhóm menu
  Widget _buildSection(List<Widget> children) {
    return Container(
      color: const Color(0xFF1E1E1E), // Màu nền giống AppBar
      child: Column(
        children: children,
      ),
    );
  }

  // Widget hỗ trợ tạo từng dòng menu
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? trailingText,
    Color textColor = Colors.white,
    Color iconColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontSize: 15),
      ),
      trailing: trailingText != null
          ? Text(
        trailingText,
        style: const TextStyle(color: Colors.white70, fontSize: 14),
      )
          : null,
      onTap: onTap,
    );
  }

  // Dialog xác nhận Đăng xuất
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
        content: const Text('Bạn có chắc chắn muốn đăng xuất không?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              // Xử lý logic đăng xuất (Riverpod/SharedPreferences) ở đây
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã đăng xuất')),
              );
            },
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
