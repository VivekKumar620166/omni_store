import 'package:flutter/material.dart';
import 'package:offline_storage_core/offline_storage_core.dart';

void main() {
  OfflineStorageLogger.global = OfflineStorageLogger.debugDefault;
  final db = AppDatabase(openInMemoryDatabase());
  runApp(MaterialApp(home: Scaffold(body: Center(child: Text('DB ready: ${db.schemaVersion}')))));
}
