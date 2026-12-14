import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../app_database.dart';
import '../models/region_api_model.dart';

/// Kontrak cache agar repository dapat diuji tanpa database sungguhan.
abstract interface class RegionCache {
  Future<List<RegionApiModel>?> read(String key);
  Future<void> write(String key, List<RegionApiModel> regions);
}

/// Cache SQLite untuk hasil REST wilayah. Data lama tetap dapat dibaca
/// ketika perangkat sedang luring atau API sedang tidak tersedia.
class RegionCacheDataSource implements RegionCache {
  RegionCacheDataSource({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  @override
  Future<List<RegionApiModel>?> read(String key) async {
    final db = await _database.database;
    final rows = await db.query(
      'api_cache',
      columns: ['data_json'],
      where: 'cache_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final decoded = jsonDecode(rows.first['data_json'] as String);
    if (decoded is! List) return null;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(RegionApiModel.fromJson)
        .where((region) => region.code.isNotEmpty && region.name.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<void> write(String key, List<RegionApiModel> regions) async {
    final db = await _database.database;
    await db.insert('api_cache', {
      'cache_key': key,
      'data_json': jsonEncode(
        regions.map((region) => region.toJson()).toList(),
      ),
      'updated_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

