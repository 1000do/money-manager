import 'package:money_manager/DAO/ExpenseRecordDAO.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';

import '../Models/ExpenseRecord.dart';

part 'Expense_Record_notifier.g.dart';

@Riverpod(keepAlive: true)
class ExpenseRecordNotifier extends _$ExpenseRecordNotifier{
  final _expenseRecordDAO = ExpenseRecordDAO.instance;
  final double _defaultWarningThreshold = 1000000;
  final double _defaultLimitThreshold = 3000000;
  @override
  Future<ExpenseRecord?> build(int accountId, DateTime startDate) async{
    return await _expenseRecordDAO.getExpenseRecord(accountId, startDate);
  }

  Future<void> setResetDay(ExpenseRecord expenseRecord, int resetDay) async{
    //Null-safety
    final json = expenseRecord.toJson();
    final startDateStr = json['start_date'] as String?;
    if (startDateStr == null) return;

    //Calculate start date and end date
    final startDate = DateTime.parse(startDateStr);
    json['end_date'] = _calculateEndDate(startDate, resetDay).toIso8601String().split('T')[0];
    json['start_date'] = DateTime(startDate.year, startDate.month, resetDay).toIso8601String().split('T')[0];

    //DB update
    await _expenseRecordDAO.updateExpenseRecord(ExpenseRecord.fromJson(json));

    //Kill current state and call build()
    ref.invalidateSelf();
    await future;

  }

  Future<void> toggleExpenseWarning(ExpenseRecord expenseRecord) async{
    //Null-safety
    final json = expenseRecord.toJson();
    final warningToggle = json['warning_toggle'] as bool?;
    if (warningToggle == null) return;

    //DB update
    json['warning_toggle'] = !warningToggle;
    final updatedRecord =  await _expenseRecordDAO.updateExpenseRecord(ExpenseRecord.fromJson(json));

    //Set amount to default on turned on
    if(updatedRecord != null && updatedRecord.warningToggle == true){
      await setWarningThreshold(updatedRecord, _defaultWarningThreshold);
    }

    //kill the current state and call build()
    ref.invalidateSelf();
    await future;
  }
  Future<void> toggleExpenseLimit(ExpenseRecord expenseRecord) async{
    //Null-safety
    final json = expenseRecord.toJson();
    final limitToggle = json['limit_toggle'] as bool?;
    if(limitToggle == null) return;

    //DB update
    json['limit_toggle'] = !limitToggle;
    final updatedRecord = await _expenseRecordDAO.updateExpenseRecord(ExpenseRecord.fromJson(json));

    //Set amount to default on turned on
    if(updatedRecord != null && updatedRecord.limitToggle == true){
      await setLimitThreshold(updatedRecord, _defaultLimitThreshold);
    }

    //kill the current state and call build()
    ref.invalidateSelf();
    await future;

  }

  Future<void> setWarningThreshold(ExpenseRecord expenseRecord, double warningThreshold) async{
    //check if warning turned on
    final json = expenseRecord.toJson();
    final warningToggle = json['warning_toggle'] as bool?;
    if (warningToggle != null && !warningToggle ) return;

    //business logic for warning threshold
    final limitThreshold = json['limit_amount'];

    json['warning_amount'] =  limitThreshold == null || warningThreshold <= limitThreshold
    ? warningThreshold
    : limitThreshold;

    //DB update
    await _expenseRecordDAO.updateExpenseRecord(ExpenseRecord.fromJson(json));

    //kill the current state and call build()
    ref.invalidateSelf();
    await future;
  }

  Future<void> setLimitThreshold(ExpenseRecord expenseRecord, double limitThreshold) async{
    //check if limit turned on
    final json = expenseRecord.toJson();
    final limitToggle = json['limit_toggle'] as bool?;
    if(limitToggle != null && !limitToggle) return;

    //business logic for limit threshold
    final warningThreshold = json['warning_amount'];
    json['limit_amount'] =  warningThreshold == null || limitThreshold >= warningThreshold
        ? limitThreshold
        : warningThreshold;

    //DB update
    await _expenseRecordDAO.updateExpenseRecord(ExpenseRecord.fromJson(json));

    //kill the current state and call build()
    ref.invalidateSelf();
    await future;
  }


  DateTime _calculateEndDate(DateTime startDate, int anchorDay) {
    // 1. Move to the next month
    int nextMonth = startDate.month + 1;
    int nextYear = startDate.year;

    if (nextMonth > 12) {
      nextMonth = 1;
      nextYear++;
    }

    // 2. Find the last day of that next month
    // (By setting day to 0 of the month after next)
    int lastDayOfNextMonth = DateTime(nextYear, nextMonth + 1, 0).day;

    // 3. Pick the smaller of the anchorDay or the lastDayOfNextMonth
    int actualDay = (anchorDay > lastDayOfNextMonth) ? lastDayOfNextMonth : anchorDay;

    // 4. The end_date is one day before the next cycle starts
    return DateTime(nextYear, nextMonth, actualDay).subtract(Duration(days: 1));
  }

}