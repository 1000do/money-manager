
import 'package:money_manager/Database/DatabaseHelper.dart';

import '../Models/ExpenseRecord.dart';

class ExpenseRecordDAO {
  ExpenseRecordDAO._privateConstructor();
  static final ExpenseRecordDAO instance = ExpenseRecordDAO._privateConstructor();

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<ExpenseRecord?> getExpenseRecord(int accountId, DateTime today) async{
    final db = await _dbHelper.database;

    final resultSet = await db.query(
        'expense_records',
        where: 'account_id = ? AND start_date <= ? AND end_date >= ?',
        whereArgs: [
          accountId,
          today.toIso8601String().split('T')[0],
          today.toIso8601String().split('T')[0]
        ]
    );
    if (resultSet.isEmpty) return null;
    return ExpenseRecord.fromJson(resultSet.first);
  }

  Future<ExpenseRecord?> insertExpenseRecord(ExpenseRecord expenseRecord) async{
    final db = await _dbHelper.database;

    try {
      final recordId = await db.insert(
          'expense_records',
          expenseRecord.toJson()
      );

      if (recordId > 0) {
        return ExpenseRecord(
            recordId: recordId,
            accountId: expenseRecord.accountId,
            warningAmount: expenseRecord.warningAmount,
            limitAmount: expenseRecord.limitAmount,
            startDate: expenseRecord.startDate,
            endDate: expenseRecord.endDate,
            warningToggle: expenseRecord.warningToggle,
            limitToggle: expenseRecord.limitToggle);
      }

      print('Fail to perform insertExpenseRecord');
    }
    catch(e){
      print('An error occurred during insertExpenseRecord: $e');

    }
    return null;
  }

  Future<ExpenseRecord?> updateExpenseRecord(ExpenseRecord expenseRecord) async{
    final db = await _dbHelper.database;
    try {
      final rowsAffected =  await db.update(
          'expense_records',
          expenseRecord.toJson(),
          where: 'record_id = ?',
          whereArgs: [expenseRecord.recordId]);

      // SUCCESS: Early exit if update successfully
      if(rowsAffected > 0){
        return expenseRecord;
      }

      print('Fail to update DB via updateExpenseRecord, rowsAffected: $rowsAffected');
    }
    catch(e){
      print('An error occurred during updateExpenseRecord: $e');
    }
    return null;
  }




}