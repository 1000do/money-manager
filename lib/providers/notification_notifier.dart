import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_manager/DAO/NotificationDAO.dart';
import 'package:money_manager/Models/Transaction.dart';
import 'package:money_manager/providers/Expense_Record_notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../Models/ExpenseRecord.dart';
import '../Models/Notification.dart' as model;

part 'notification_notifier.g.dart';

@Riverpod(keepAlive: true)
class NotificationNotifier extends _$NotificationNotifier{
  final notificationDAO = NotificationDAO.instance;

  @override
  void build() => null; // We use this purely for logic

  Future<void> checkAndFire(BuildContext context, {int notiLevel = 0}) async {
    // 1. Get current data from ExpenseRecordProvider
    final expenseData = await ref.read(expenseRecordProvider.future);
    final record = expenseData['expense_record'] as ExpenseRecord?;
    final transactions = expenseData['expense_transactions'] as List<Transaction>? ?? [];

    if (record == null) return;

    if (notiLevel < 0 || notiLevel > 2) {
      print('Invalid notification level! Accept [0,1,2] only.');
      return;
    }

    // 2. Calculate cumulative expense
    double totalExpense = transactions.fold(0, (sum, item) => sum + item.amount);

    String? alertMessage;
    String? title;
    Color color = Colors.red;
    Icon icon = Icon(Icons.warning, color: Colors.white);


    // 3. Logic check (Priority: Limit > Warning)
    if (notiLevel != 1 && record.limitToggle && totalExpense >= (record.limitAmount ?? 0)) {
      title = 'Báo động đỏ';
      alertMessage =
      'Bạn đã vượt quá hạn mức chi tiêu (${formatThresholdAmount(record.limitAmount ?? 0)})!';
    } else if (notiLevel != 2 && record.warningToggle && totalExpense >= (record.warningAmount ?? 0)) {
      title = 'Cảnh báo';
      color = Colors.orange;
      icon = Icon(Icons.notifications_active_rounded, color: Colors.white);
      alertMessage =
      'Chi tiêu đã chạm mức (${formatThresholdAmount(record.warningAmount ?? 0)})!';
    }

    if (alertMessage != null) {
      final newNotification = model.Notification(
        accountId: record.accountId,
        message: alertMessage,
        createdDate: DateTime.now().toIso8601String().split('T')[0],
        isRead: false,
      );

      // 4. Save to Database
      await notificationDAO.insertNotification(newNotification);

      // 5. Fire Flushbar
      if (context.mounted) {
        Flushbar(
          title: title,
          message: alertMessage,
          duration: const Duration(seconds: 4),
          margin: const EdgeInsets.all(8),
          borderRadius: BorderRadius.circular(8),
          backgroundColor: color,
          icon: icon,
          flushbarPosition: FlushbarPosition.TOP,
          dismissDirection: FlushbarDismissDirection.HORIZONTAL,
        ).show(context);
      }
    }
  }

  String formatThresholdAmount(double amount){
    return NumberFormat.compact(locale: 'vi_VN').format(amount);
  }


}