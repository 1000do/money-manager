import 'package:flutter/material.dart';
import 'package:money_manager/Database/DatabaseHelper.dart';
import '../Models/Notification.dart' as model;

class NotificationDAO{
  NotificationDAO._privateConstructor();

  static final NotificationDAO instance = NotificationDAO._privateConstructor();

  final _dbHelper = DatabaseHelper.instance;

  Future<model.Notification?> insertNotification (model.Notification notification) async{
    final db = await _dbHelper.database;

    try{

    final rowsAffected = await db.insert('notifications', notification.toJson());

    if(rowsAffected > 0){
      return notification;
    }

    print('Fail to perform insertNotification');
    }catch(e){
      print('An error occurred when insertNotification: ${e}');
    }
    return null;

  }
}