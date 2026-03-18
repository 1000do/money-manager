import 'package:money_manager/DAO/ExpenseRecordDAO.dart';
import 'package:money_manager/Models/Transaction.dart';
import 'package:money_manager/providers/Transaction_notifier.dart';
import 'package:money_manager/providers/shared_prefs_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../Models/ExpenseRecord.dart';
import 'account_notifier.dart';

part 'Expense_Record_notifier.g.dart';

@Riverpod(keepAlive: true)
class ExpenseRecordNotifier extends _$ExpenseRecordNotifier {
  final _expenseRecordDAO = ExpenseRecordDAO.instance;
  final double _defaultWarningThreshold = 1000000;
  final double _defaultLimitThreshold = 3000000;

  @override
  Future<Map<String, dynamic>> build() async {
    final account = await ref.watch(accountProvider.future);
    final accountId = account?.accountId;
    if (accountId == null) return {};

    final prefs = ref.read(sharedPreferencesProvider);

    final now = DateTime.now();

    var resetDay = prefs.getInt('reset_day_$accountId');
    if (resetDay == null) {
      resetDay = now.day;
      await saveResetDay(resetDay,accountId);
    }

    final resetCycle = _calculateCycle(now, resetDay);
    final startDate = resetCycle['start_date'] as DateTime;
    final endDate = resetCycle['end_date'] as DateTime;

    var expenseRecord =
        await _expenseRecordDAO.getExpenseRecord(accountId, now);

    expenseRecord ??= await createExpenseRecord(startDate, endDate);

    final expenseTransactions = ref.watch(transactionProvider).maybeWhen(
        data: (list) => list.where((transaction) {
              final date = DateTime.tryParse(transaction.transactionDate ?? '');
              final type = transaction.transactionType;

              return type == 'expense' &&
                  date != null &&
                  date.isAfter(startDate.subtract(Duration(seconds: 1))) &&
                  date.isBefore(endDate.add(Duration(seconds: 1)));
            }).toList(),
        orElse: () => <Transaction>[]);

    return {
      'expense_record': expenseRecord,
      'expense_transactions': expenseTransactions
    };
  }

  Future<ExpenseRecord?> createExpenseRecord(
      DateTime startDate, DateTime endDate) async {
    final account = await ref.read(accountProvider.future);
    final accountId = account?.accountId;
    if (accountId == null) return null;

    final record = ExpenseRecord(
        accountId: accountId,
        warningAmount: _defaultWarningThreshold,
        limitAmount: _defaultLimitThreshold,
        startDate: startDate.toIso8601String().split('T')[0],
        endDate: endDate.toIso8601String().split('T')[0],
        warningToggle: false,
        limitToggle: false);

    return await _expenseRecordDAO.insertExpenseRecord(record);
  }

  Future<bool> saveResetDay(int resetDay, int accountId) async {
    final prefs = ref.read(sharedPreferencesProvider);
    return await prefs.setInt('reset_day_$accountId', resetDay);
  }

  Future<void> setResetDay(ExpenseRecord expenseRecord, int resetDay) async {
    //save to local_storage
    await saveResetDay(resetDay,expenseRecord.accountId);

    final json = expenseRecord.toJson();
    final resetCycle = _calculateCycle(DateTime.now(), resetDay);

    //Calculate start date and end date
    json['start_date'] =
        resetCycle['start_date']?.toIso8601String().split('T')[0];
    json['end_date'] = resetCycle['end_date']?.toIso8601String().split('T')[0];

    //DB update
    await _expenseRecordDAO.updateExpenseRecord(ExpenseRecord.fromJson(json));

    //Kill current state and call build()
    ref.invalidateSelf();
    await future;
  }

  Future<void> toggleExpenseWarning(ExpenseRecord expenseRecord) async {
    //Null-safety
    final json = expenseRecord.toJson();
    final warningToggle = json['warning_toggle'] as int?;
    if (warningToggle == null) return;

    //DB update
    // If toggle == 1 -> switch to 0 (false)
    // Else switch to 1 (true)
    json['warning_toggle'] = warningToggle == 1 ? 0 : 1;
    final updatedRecord = await _expenseRecordDAO
        .updateExpenseRecord(ExpenseRecord.fromJson(json));

    //Set amount to default on turned on
    if (updatedRecord != null && updatedRecord.warningToggle == true) {
      await setWarningThreshold(updatedRecord, _defaultWarningThreshold);
    }

    //kill the current state and call build()
    ref.invalidateSelf();
    await future;
  }

  Future<void> toggleExpenseLimit(ExpenseRecord expenseRecord) async {
    //Null-safety
    final json = expenseRecord.toJson();
    final limitToggle = json['limit_toggle'] as int?;
    if (limitToggle == null) return;

    //DB update
    json['limit_toggle'] = limitToggle == 1 ? 0 : 1;
    final updatedRecord = await _expenseRecordDAO
        .updateExpenseRecord(ExpenseRecord.fromJson(json));

    //Set amount to default on turned on
    if (updatedRecord != null && updatedRecord.limitToggle == true) {
      await setLimitThreshold(updatedRecord, _defaultLimitThreshold);
    }

    //kill the current state and call build()
    ref.invalidateSelf();
    await future;
  }

  Future<void> setWarningThreshold(
      ExpenseRecord expenseRecord, double warningThreshold) async {
    //check if warning turned on
    final json = expenseRecord.toJson();
    final warningToggle = json['warning_toggle'] as int? ?? 0;
    if (warningToggle == 0) return;

    //business logic for warning threshold
    final limitThreshold = json['limit_amount'];
    final limitToggle = json['limit_toggle'] as int? ?? 0;

    json['warning_amount'] = limitToggle == 0 ||
            limitThreshold == null ||
            warningThreshold <= limitThreshold
        ? warningThreshold
        : limitThreshold;

    //DB update
    await _expenseRecordDAO.updateExpenseRecord(ExpenseRecord.fromJson(json));

    //kill the current state and call build()
    ref.invalidateSelf();
    await future;
  }

  Future<void> setLimitThreshold(
      ExpenseRecord expenseRecord, double limitThreshold) async {
    //check if limit turned on
    final json = expenseRecord.toJson();
    final limitToggle = json['limit_toggle'] as int? ?? 0;
    if (limitToggle == 0) return;

    //business logic for limit threshold
    final warningThreshold = json['warning_amount'];
    final warningToggle = json['warning_toggle'] as int? ?? 0;
    json['limit_amount'] = warningToggle == 0 ||
            warningThreshold == null ||
            limitThreshold >= warningThreshold
        ? limitThreshold
        : warningThreshold;

    //DB update
    await _expenseRecordDAO.updateExpenseRecord(ExpenseRecord.fromJson(json));

    //kill the current state and call build()
    ref.invalidateSelf();
    await future;
  }

  DateTime _clampDay(int year, int month, int day) {
    int lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day > lastDay ? lastDay : day);
  }

  Map<String, DateTime> _calculateCycle(DateTime today, int resetDay) {
    DateTime thisMonthAnchor = _clampDay(today.year, today.month, resetDay);

    DateTime start;

    if (today.isBefore(thisMonthAnchor)) {
      start = _clampDay(today.year, today.month - 1, resetDay);
    } else {
      start = thisMonthAnchor;
    }

    DateTime nextAnchor = _clampDay(start.year, start.month + 1, resetDay);
    DateTime end = nextAnchor.subtract(Duration(days: 1));

    return {
      "start_date": start,
      "end_date": end,
    };
  }
}
