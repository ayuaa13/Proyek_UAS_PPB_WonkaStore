import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart' as p;

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    if (kIsWeb) {
      // Implementasi SQLite Web menyimpan database pada IndexedDB browser.
      databaseFactory = databaseFactoryFfiWeb;
      _database = await openDatabase(
        'wonka_store.db',
        version: 3,
        onConfigure: _configure,
        onCreate: _createSchema,
        onUpgrade: _upgradeSchema,
      );
    } else {
      final databasesPath = await getDatabasesPath();
      _database = await openDatabase(
        p.join(databasesPath, 'wonka_store.db'),
        version: 3,
        onConfigure: _configure,
        onCreate: _createSchema,
        onUpgrade: _upgradeSchema,
      );
    }
    return _database!;
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE users ADD COLUMN profile_photo TEXT');
      await db.execute('ALTER TABLE orders ADD COLUMN phone TEXT');
      await db.execute('ALTER TABLE orders ADD COLUMN address_line TEXT');
      await db.execute('ALTER TABLE orders ADD COLUMN province_name TEXT');
      await db.execute('ALTER TABLE orders ADD COLUMN regency_name TEXT');
      await db.execute('ALTER TABLE orders ADD COLUMN district_name TEXT');
      await db.execute('ALTER TABLE orders ADD COLUMN village_name TEXT');
      await db.execute('ALTER TABLE orders ADD COLUMN payment_method TEXT');
      await db.execute('ALTER TABLE orders ADD COLUMN latitude REAL');
      await db.execute('ALTER TABLE orders ADD COLUMN longitude REAL');
      await db.execute('''
        CREATE TABLE favorites (
          user_id INTEGER NOT NULL,
          product_id TEXT NOT NULL,
          created_at TEXT NOT NULL,
          PRIMARY KEY(user_id, product_id),
          FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
          FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
        )
      ''');
      await db.execute('''
        CREATE TABLE customer_profiles (
          user_id INTEGER PRIMARY KEY,
          phone TEXT NOT NULL DEFAULT '',
          address_line TEXT NOT NULL DEFAULT '',
          province_code TEXT NOT NULL DEFAULT '',
          province_name TEXT NOT NULL DEFAULT '',
          regency_code TEXT NOT NULL DEFAULT '',
          regency_name TEXT NOT NULL DEFAULT '',
          district_code TEXT NOT NULL DEFAULT '',
          district_name TEXT NOT NULL DEFAULT '',
          village_code TEXT NOT NULL DEFAULT '',
          village_name TEXT NOT NULL DEFAULT '',
          payment_method TEXT NOT NULL DEFAULT 'Transfer Bank (Simulasi)',
          latitude REAL,
          longitude REAL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
        )
      ''');
    }
    if (oldVersion < 3) {
      await _createApiCacheTable(db);
    }
  }

  Future<void> _configure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE COLLATE NOCASE,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user' CHECK(role IN ('user', 'admin')),
        created_at TEXT NOT NULL,
        profile_photo TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        tagline TEXT NOT NULL,
        description TEXT NOT NULL,
        price INTEGER NOT NULL CHECK(price >= 0),
        stock INTEGER NOT NULL DEFAULT 0 CHECK(stock >= 0),
        category TEXT NOT NULL,
        image TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        product_id TEXT NOT NULL,
        quantity INTEGER NOT NULL CHECK(quantity > 0),
        UNIQUE(user_id, product_id),
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE vouchers (
        code TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        discount_type TEXT NOT NULL CHECK(discount_type IN ('percent', 'fixed')),
        discount_value INTEGER NOT NULL,
        min_purchase INTEGER NOT NULL DEFAULT 0,
        max_discount INTEGER NOT NULL DEFAULT 0,
        expires_at TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE voucher_claims (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        voucher_code TEXT NOT NULL,
        claimed_at TEXT NOT NULL,
        used_at TEXT,
        UNIQUE(user_id, voucher_code),
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY(voucher_code) REFERENCES vouchers(code) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        subtotal INTEGER NOT NULL,
        discount INTEGER NOT NULL,
        total INTEGER NOT NULL,
        voucher_code TEXT,
        status TEXT NOT NULL DEFAULT 'Diproses',
        items_json TEXT NOT NULL,
        phone TEXT,
        address_line TEXT,
        province_name TEXT,
        regency_name TEXT,
        district_name TEXT,
        village_name TEXT,
        payment_method TEXT,
        latitude REAL,
        longitude REAL,
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE favorites (
        user_id INTEGER NOT NULL,
        product_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        PRIMARY KEY(user_id, product_id),
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE customer_profiles (
        user_id INTEGER PRIMARY KEY,
        phone TEXT NOT NULL DEFAULT '',
        address_line TEXT NOT NULL DEFAULT '',
        province_code TEXT NOT NULL DEFAULT '',
        province_name TEXT NOT NULL DEFAULT '',
        regency_code TEXT NOT NULL DEFAULT '',
        regency_name TEXT NOT NULL DEFAULT '',
        district_code TEXT NOT NULL DEFAULT '',
        district_name TEXT NOT NULL DEFAULT '',
        village_code TEXT NOT NULL DEFAULT '',
        village_name TEXT NOT NULL DEFAULT '',
        payment_method TEXT NOT NULL DEFAULT 'Transfer Bank (Simulasi)',
        latitude REAL,
        longitude REAL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_orders_created_at ON orders(created_at)',
    );
    await db.execute('CREATE INDEX idx_orders_user_id ON orders(user_id)');
    await _createApiCacheTable(db);
  }

  Future<void> _createApiCacheTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS api_cache (
        cache_key TEXT PRIMARY KEY,
        data_json TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }
}

