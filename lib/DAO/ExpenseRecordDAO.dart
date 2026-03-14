import 'dart:convert';

import 'package:money_manager/Database/DatabaseHelper.dart';

import '../Models/ExpenseRecord.dart';

class ExpenseRecordDAO {
  ExpenseRecordDAO._privateConstructor();
  static final ExpenseRecordDAO instance = ExpenseRecordDAO._privateConstructor();

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<ExpenseRecord?> getExpenseRecord(int accountId, DateTime startDate) async{
    final db = await _dbHelper.database;

    final resultSet = await db.query(
        'expense_records',
        where: 'account_id = ? AND start_date = ?',
        whereArgs: [accountId,startDate.toIso8601String().split('T')[0]]
    );
    if (resultSet.isEmpty) return null;
    return ExpenseRecord.fromJson(resultSet.first);
  }

  Future<int> insertExpenseRecord(ExpenseRecord expenseRecord) async{
    final db = await _dbHelper.database;

    return await db.insert(
      'expense_records',
        expenseRecord.toJson()
    );
  }

  Future<ExpenseRecord?> updateExpenseRecord(ExpenseRecord expenseRecord) async{
    final db = await _dbHelper.database;
    try {
      await db.update(
          'expense_records',
          expenseRecord.toJson(),
          where: 'record_id = ?',
          whereArgs: [expenseRecord.recordId]);
      return expenseRecord;
    }
    catch(e){
      print('An error occurred during updateExpenseRecord: $e');
    }
    return null;
  }

  Future<ExpenseRecord?> toggleExpenseWarning(ExpenseRecord expenseRecord) async {
    final db = await _dbHelper.database;
    try {
      await db.rawUpdate(
          '''
        UPDATE expense_records 
        SET warning_toggle = NOT warning_toggle
        WHERE record_id = ?
        ''',
          [expenseRecord.recordId]);
      return expenseRecord;
    }
    catch(e){
      print('An error occurred during toggleExpenseWarning: $e');
    }
    return null;
  }

  Future<ExpenseRecord?> toggleExpenseLimit(ExpenseRecord expenseRecord) async {
    final db = await _dbHelper.database;
    await db.rawUpdate(
        '''
        UPDATE expense_records 
        SET limit_toggle = NOT limit_toggle
        WHERE record_id = ?
        ''',
        [expenseRecord.recordId])
    .then((_){
      return expenseRecord;
    })
    .catchError((e){
      print('An error occurred during toggleExpenseLimit: $e');
      throw e;
    });
    return null;
  }


}