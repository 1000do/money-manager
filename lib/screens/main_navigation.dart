import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:money_manager/screens/report/report_screen.dart';
import 'package:money_manager/screens/settings/settings_screen.dart';

import 'calendar/calendar_screen.dart';
import 'input/input_screen.dart';


class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
// danh sach man hinh
  final List<Widget> _screen = [
    const InputScreen(), // 0
    const CalendarScreen(),
    const ReportScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screen[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.edit),
            label: 'Nhập vào',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Lịch',
          ),

          BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart), label: 'Thống kê'),

          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: 'Khác'),
        ],
      ),
    );
  }
}
