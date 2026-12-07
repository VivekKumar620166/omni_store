// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:omni_store/omni_store.dart';

void main() {
  OfflineStorageLogger.global = OfflineStorageLogger.debugDefault;
  final db = AppDatabase.inMemory();
  runApp(MaterialApp(home: Scaffold(body: Center(child: Text('DB ready: ${db.schemaVersion}')))));
}
