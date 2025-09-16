// database/database.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static const _databaseName = 'ai_palm_reader.db';
  static const _databaseVersion = 1;

  // Analysis table constants
  static const table = 'scan_history';
  static const columnId = 'id';
  static const columnName = 'name';
  static const columnImagePath = 'image_path';
  static const columnResult = 'result';
  static const columnTimestamp = 'timestamp';
  static const columnReadingType = 'reading_type';
  static const columnConfidence = 'confidence';
  static const columnMainFeatures = 'main_features';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnName TEXT NOT NULL,
        $columnImagePath TEXT NOT NULL,
        $columnResult TEXT NOT NULL,
        $columnTimestamp INTEGER NOT NULL,
        $columnReadingType TEXT,
        $columnConfidence REAL,
        $columnMainFeatures TEXT
      )
    ''');
  }

  // Analysis table operations
  Future<int> insertAnalysis(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert(table, row);
  }

  Future<List<Map<String, dynamic>>> getAllAnalysis() async {
    final db = await database;
    return await db.query(
      table,
      columns: [
        columnId,
        columnName,
        columnResult,
        columnTimestamp,
        columnReadingType,
        columnConfidence,
        columnMainFeatures
      ],
      orderBy: '$columnTimestamp DESC',
    );
  }

  Future<Uint8List?> getAnalysisImage(int id) async {
    final db = await database;
    final result = await db.query(
      table,
      columns: [columnImagePath],
      where: '$columnId = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final imagePath = result.first[columnImagePath] as String;
      if (imagePath.isNotEmpty) {
        return await File(imagePath).readAsBytes();
      }
    }
    return null;
  }

  Future<int> deleteAnalysis(int id) async {
    final db = await database;
    // First get the image path to delete the file
    final result = await db.query(
      table,
      columns: [columnImagePath],
      where: '$columnId = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final imagePath = result.first[columnImagePath] as String?;
      if (imagePath != null && imagePath.isNotEmpty) {
        try {
          await File(imagePath).delete();
        } catch (e) {
          debugPrint('Error deleting image file: $e');
        }
      }
    }

    return await db.delete(table, where: '$columnId = ?', whereArgs: [id]);
  }
}