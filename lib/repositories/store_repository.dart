import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../data/app_database.dart';
import '../data/catalog_api_service.dart';
import '../models/product.dart';
import '../models/checkout_details.dart';
import '../models/store_order.dart';
import '../models/store_user.dart';
import '../models/store_voucher.dart';
import '../domain/repositories/store_repository.dart' as domain;

class StoreRepository implements domain.StoreRepositoryContract {
  StoreRepository({CatalogApiService? catalogService})
    : _catalogService = catalogService ?? CatalogApiService();

  final CatalogApiService _catalogService;
  final AppDatabase _database = AppDatabase.instance;
  static const String _sessionKey = 'wonka_session_user_id';
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  String _hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  @override
  Future<void> initialize() async {
    final db = await _database.database;
    await _seedUsers(db);
    await _seedVouchers(db);
    final apiProducts = await _catalogService.fetchProducts();
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM products'),
        ) ??
        0;
    if (count == 0) {
      final batch = db.batch();
      for (final product in apiProducts) {
        batch.insert(
          'products',
          product.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    } else {
      // Katalog dari API memperbarui metadata, tetapi stok yang dikelola admin tetap dipertahankan.
      for (final product in apiProducts) {
        await db.update(
          'products',
          {
            'name': product.name,
            'tagline': product.tagline,
            'description': product.description,
            'price': product.price,
            'category': product.category,
            'image': product.image,
          },
          where: 'id = ?',
          whereArgs: [product.id],
        );
        final exists = await db.query(
          'products',
          columns: ['id'],
          where: 'id = ?',
          whereArgs: [product.id],
        );
        if (exists.isEmpty) await db.insert('products', product.toMap());
      }
    }
  }

  Future<void> _seedUsers(Database db) async {
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM users'),
        ) ??
        0;
    if (count > 0) return;
    final now = DateTime.now().toIso8601String();
    await db.insert('users', {
      'name': 'Willy Wonka',
      'email': 'admin@wonka.com',
      'password_hash': _hashPassword('admin123'),
      'role': 'admin',
      'created_at': now,
    });
    await db.insert('users', {
      'name': 'Charlie Bucket',
      'email': 'user@wonka.com',
      'password_hash': _hashPassword('user123'),
      'role': 'user',
      'created_at': now,
    });
  }

  Future<void> _seedVouchers(Database db) async {
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM vouchers'),
        ) ??
        0;
    if (count > 0) return;
    final expiry = DateTime(2030, 12, 31).toIso8601String();
    final vouchers = [
      {
        'code': 'WONKA10',
        'title': 'Sweet Welcome',
        'description': 'Diskon 10% untuk belanja minimal Rp100.000.',
        'discount_type': 'percent',
        'discount_value': 10,
        'min_purchase': 100000,
        'max_discount': 30000,
        'expires_at': expiry,
        'is_active': 1,
      },
      {
        'code': 'GOLD25',
        'title': 'Golden Ticket',
        'description': 'Diskon 25% untuk belanja minimal Rp200.000.',
        'discount_type': 'percent',
        'discount_value': 25,
        'min_purchase': 200000,
        'max_discount': 50000,
        'expires_at': expiry,
        'is_active': 1,
      },
      {
        'code': 'SWEET15',
        'title': 'Chocolate Treat',
        'description':
            'Potongan langsung Rp15.000 untuk belanja minimal Rp75.000.',
        'discount_type': 'fixed',
        'discount_value': 15000,
        'min_purchase': 75000,
        'max_discount': 15000,
        'expires_at': expiry,
        'is_active': 1,
      },
    ];
    final batch = db.batch();
    for (final voucher in vouchers) {
      batch.insert('vouchers', voucher);
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<int?> savedSessionUserId() => _preferences.getInt(_sessionKey);

  @override
  Future<void> saveSession(int userId) =>
      _preferences.setInt(_sessionKey, userId);

  @override
  Future<void> clearSession() => _preferences.remove(_sessionKey);

  @override
  Future<StoreUser?> userById(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : StoreUser.fromMap(rows.first);
  }

  @override
  Future<StoreUser?> login(String email, String password) async {
    final db = await _database.database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email.trim().toLowerCase(), _hashPassword(password)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final user = StoreUser.fromMap(rows.first);
    await saveSession(user.id);
    return user;
  }

  @override
  Future<String?> register(String name, String email, String password) async {
    final db = await _database.database;
    try {
      final id = await db.insert('users', {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password_hash': _hashPassword(password),
        'role': 'user',
        'created_at': DateTime.now().toIso8601String(),
      });
      await saveSession(id);
      return null;
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        return 'Email tersebut sudah terdaftar.';
      }
      return 'Pendaftaran gagal. Periksa kembali data Anda.';
    }
  }

  @override
  Future<List<Product>> getProducts() async {
    final db = await _database.database;
    final rows = await db.query(
      'products',
      orderBy: "CASE category WHEN 'Signature' THEN 1 WHEN 'Premium' THEN 2 WHEN 'Classic' THEN 3 ELSE 4 END, name",
    );
    return rows.map(Product.fromMap).toList();
  }

  @override
  Future<List<StoreUser>> getUsers() async {
    final db = await _database.database;
    final rows = await db.query('users', orderBy: 'created_at DESC');
    return rows.map(StoreUser.fromMap).toList();
  }

  @override
  Future<List<StoreVoucher>> getVouchers() async {
    final db = await _database.database;
    final rows = await db.query('vouchers', orderBy: 'min_purchase ASC');
    return rows.map(StoreVoucher.fromMap).toList();
  }

  @override
  Future<Set<String>> getClaimedVouchers(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'voucher_claims',
      columns: ['voucher_code'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map((row) => row['voucher_code'] as String).toSet();
  }

  @override
  Future<Set<String>> getUsedVouchers(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'voucher_claims',
      columns: ['voucher_code'],
      where: 'user_id = ? AND used_at IS NOT NULL',
      whereArgs: [userId],
    );
    return rows.map((row) => row['voucher_code'] as String).toSet();
  }

  @override
  Future<Set<String>> getFavorites(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'favorites',
      columns: ['product_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map((row) => row['product_id'] as String).toSet();
  }

  @override
  Future<void> setFavorite(
    int userId,
    String productId,
    bool isFavorite,
  ) async {
    final db = await _database.database;
    if (isFavorite) {
      await db.insert('favorites', {
        'user_id': userId,
        'product_id': productId,
        'created_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete(
        'favorites',
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, productId],
      );
    }
  }

  @override
  Future<void> updateProfilePhoto(int userId, String? base64Photo) async {
    final db = await _database.database;
    await db.update(
      'users',
      {'profile_photo': base64Photo},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  @override
  Future<SavedCheckoutProfile?> getSavedCheckoutProfile(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'customer_profiles',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return rows.isEmpty ? null : SavedCheckoutProfile.fromMap(rows.first);
  }

  @override
  Future<Map<String, int>> getCart(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'cart_items',
      columns: ['product_id', 'quantity'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return {
      for (final row in rows)
        row['product_id'] as String: row['quantity'] as int,
    };
  }

  @override
  Future<void> setCartQuantity(
    int userId,
    String productId,
    int quantity,
  ) async {
    final db = await _database.database;
    if (quantity <= 0) {
      await db.delete(
        'cart_items',
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, productId],
      );
      return;
    }
    await db.insert('cart_items', {
      'user_id': userId,
      'product_id': productId,
      'quantity': quantity,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> claimVoucher(int userId, String code) async {
    final db = await _database.database;
    await db.insert('voucher_claims', {
      'user_id': userId,
      'voucher_code': code,
      'claimed_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> setVoucherActive(String code, bool isActive) async {
    final db = await _database.database;
    await db.update(
      'vouchers',
      {'is_active': isActive ? 1 : 0},
      where: 'code = ?',
      whereArgs: [code],
    );
  }

  @override
  Future<void> addStock(String productId, int quantity) async {
    if (quantity <= 0) return;
    final db = await _database.database;
    await db.rawUpdate('UPDATE products SET stock = stock + ? WHERE id = ?', [
      quantity,
      productId,
    ]);
  }

  @override
  Future<List<StoreOrder>> getOrders({int? userId}) async {
    final db = await _database.database;
    final where = userId == null ? null : 'o.user_id = ?';
    final args = userId == null ? null : [userId];
    final rows = await db.rawQuery('''
      SELECT o.*, u.name AS user_name FROM orders o
      JOIN users u ON u.id = o.user_id
      ${where == null ? '' : 'WHERE $where'}
      ORDER BY o.created_at DESC
    ''', args);
    return rows.map(StoreOrder.fromMap).toList();
  }


  @override
  Future<void> checkout(
    int userId, {
    String? voucherCode,
    required CheckoutDetails details,
  }) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      final cartRows = await txn.rawQuery(
        '''
        SELECT c.product_id, c.quantity, p.name, p.price, p.stock
        FROM cart_items c JOIN products p ON p.id = c.product_id
        WHERE c.user_id = ?
      ''',
        [userId],
      );
      if (cartRows.isEmpty) throw Exception('Keranjang masih kosong.');

      var subtotal = 0;
      final lines = <Map<String, Object?>>[];
      for (final row in cartRows) {
        final quantity = row['quantity'] as int;
        final stock = row['stock'] as int;
        if (quantity > stock) {
          throw Exception('Stok ${row['name']} tidak mencukupi.');
        }
        final price = row['price'] as int;
        subtotal += price * quantity;
        lines.add({
          'productId': row['product_id'],
          'name': row['name'],
          'quantity': quantity,
          'price': price,
        });
      }

      // Simpan alamat terakhir untuk mempercepat checkout berikutnya.
      await txn.insert(
        'customer_profiles',
        details.toMap(userId),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      var discount = 0;
      String? usedCode;
      if (voucherCode != null && voucherCode.isNotEmpty) {
        final claimRows = await txn.query(
          'voucher_claims',
          where: 'user_id = ? AND voucher_code = ? AND used_at IS NULL',
          whereArgs: [userId, voucherCode],
          limit: 1,
        );
        final voucherRows = await txn.query(
          'vouchers',
          where: 'code = ? AND is_active = 1',
          whereArgs: [voucherCode],
          limit: 1,
        );
        if (claimRows.isEmpty || voucherRows.isEmpty) {
          throw Exception('Voucher belum diklaim atau sudah digunakan.');
        }
        final voucher = StoreVoucher.fromMap(voucherRows.first);
        if (DateTime.now().isAfter(voucher.expiresAt)) {
          throw Exception('Voucher sudah kedaluwarsa.');
        }
        if (subtotal < voucher.minPurchase) {
          throw Exception(
            'Minimum belanja voucher ${voucher.code} belum tercapai.',
          );
        }
        discount = voucher.discountFor(subtotal);
        usedCode = voucher.code;
      }

      await txn.insert('orders', {
        'user_id': userId,
        'created_at': DateTime.now().toIso8601String(),
        'subtotal': subtotal,
        'discount': discount,
        'total': subtotal - discount,
        'voucher_code': usedCode,
        'status': 'Diproses',
        'items_json': jsonEncode(lines),
        'phone': details.phone,
        'address_line': details.addressLine,
        'province_name': details.provinceName,
        'regency_name': details.regencyName,
        'district_name': details.districtName,
        'village_name': details.villageName,
        'payment_method': details.paymentMethod,
        'latitude': details.latitude,
        'longitude': details.longitude,
      });

      for (final row in cartRows) {
        await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?',
          [row['quantity'], row['product_id'], row['quantity']],
        );
      }
      await txn.delete('cart_items', where: 'user_id = ?', whereArgs: [userId]);
      if (usedCode != null) {
        await txn.update(
          'voucher_claims',
          {'used_at': DateTime.now().toIso8601String()},
          where: 'user_id = ? AND voucher_code = ?',
          whereArgs: [userId, usedCode],
        );
      }
    });
  }
}
