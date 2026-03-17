import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_manager/Models/ExpenseRecord.dart';
import 'package:money_manager/providers/Expense_Record_notifier.dart';
import 'package:money_manager/providers/notification_notifier.dart';

class ExpenseSettingsScreen extends ConsumerStatefulWidget {
  const ExpenseSettingsScreen({super.key});

  @override
  ConsumerState<ExpenseSettingsScreen> createState() =>
      _ExpenseSettingsScreenState();
}

class _ExpenseSettingsScreenState extends ConsumerState<ExpenseSettingsScreen> {
  final thresholdController = TextEditingController();
  int notiLevel = -1;
  @override void dispose() {
    // TODO: implement dispose
    super.dispose();
    thresholdController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expenseAsync = ref.watch(expenseRecordProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Thiết lập hạn mức chi tiêu')),
      body: expenseAsync.when(
        data: (data) {
          final record = data['expense_record'] as ExpenseRecord?;
          if (record == null)
            return const Center(child: Text("No record found"));

          ref.read(notificationProvider.notifier).checkAndFire(
                context, notiLevel: notiLevel);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Row 1: Reset Day
              ListTile(
                title: const Text("Ngày làm mới chu kì"),
                subtitle: Text(
                    "Chu kì bắt đầu ở ngày: ${DateTime.parse(record.startDate).day}"),
                onTap: () => _showDayPicker(context, ref, record),
              ),

              // Row 2 & 3: Warning Toggle and Threshold
              SwitchListTile(
                title: const Text("Cảnh báo chi tiêu"),
                value: record.warningToggle,
                onChanged: (_) {
                  notiLevel = 1;
                  ref
                    .read(expenseRecordProvider.notifier)
                    .toggleExpenseWarning(record);

                }

              ),
              ListTile(
                title: const Text('Đặt mức cảnh báo'),
                enabled: record.warningToggle,
                trailing:
                    Text(NumberFormat.compact().format(record.warningAmount)),
                onTap: () =>
                    _showThresholdPopup(context, ref, record, isLimit: false),
              ),

              // Row 4 & 5: Limit Toggle and Threshold
              SwitchListTile(
                title: const Text("Báo động chi tiêu"),
                value: record.limitToggle,
                onChanged: (_) {
                  notiLevel = 2;
                  ref
                    .read(expenseRecordProvider.notifier)
                    .toggleExpenseLimit(record);
              }
              ),
              ListTile(
                title: const Text("Đặt mức báo động"),
                enabled: record.limitToggle,
                trailing:
                    Text(NumberFormat.compact().format(record.limitAmount)),
                onTap: () =>
                    _showThresholdPopup(context, ref, record, isLimit: true),
              ),
            ],
          );


        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Text('Lỗi: $e'),
      ),

    );
  }

  void _showDayPicker(BuildContext context, WidgetRef ref, record) {
    int selectedDay = 1;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Đặt ngày làm mới chu kì"),
        content: SizedBox(
          height: 150,
          child: ListWheelScrollView(
            itemExtent: 40,
            onSelectedItemChanged: (index) => selectedDay = index + 1,
            children: List.generate(31, (i) => Text("${i + 1}")),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              notiLevel = 0;
              ref
                  .read(expenseRecordProvider.notifier)
                  .setResetDay(record, selectedDay);
              Navigator.pop(context);
            },
            child: const Text("Đặt"),
          )
        ],
      ),
    );
  }

  void _showThresholdPopup(BuildContext context, WidgetRef ref, record,
      {required bool isLimit}) {
    double multiplier = 1000000;
    showDialog(
        context: context,
        builder: (context) => StatefulBuilder(
              builder: (context, setDialogState) => AlertDialog(
                title: Text(isLimit ? "Đặt mức báo động" : 'Đặt mức cảnh báo'),
                content: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: thresholdController,
                        autofocus: true,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          hintText: "Nhập số tiền",
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 8,
                    ),
                    DropdownButton<double>(
                        value: multiplier,
                        items: [
                          DropdownMenuItem(value: 1000000, child: Text('Tr')),
                          DropdownMenuItem(value: 1000, child: Text('K')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              multiplier = value;
                            });
                          }
                        })
                  ],
                ),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Hủy')),
                  TextButton(
                    onPressed: () {
                      notiLevel = isLimit ? 2 : 1;
                      double? val = double.tryParse(thresholdController.text);
                      if (val == null || val <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Giá trị không hợp lệ, vui lòng nhập số tiền > 0!')));
                      } else {
                        val *= multiplier;
                        final notifier =
                            ref.read(expenseRecordProvider.notifier);
                        isLimit
                            ? notifier.setLimitThreshold(record, val)
                            : notifier.setWarningThreshold(record, val);
                        Navigator.pop(context);
                      }
                    },
                    child: const Text("Đặt"),
                  )
                ],
              ),
            )
    );
  }
}
