import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Mengambil katalog sebagai JSON melalui HTTP GET.
/// Untuk demo default, Flutter Web melayani file JSON dari assets melalui server lokal.
/// Endpoint online dapat diberikan lewat --dart-define=WONKA_CATALOG_API=... .
class CatalogApiService {
  CatalogApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const String _remoteEndpoint = String.fromEnvironment(
    'WONKA_CATALOG_API',
  );
  static const String _webAssetEndpoint = 'assets/assets/data/products.json';

  Future<List<Product>> fetchProducts() async {
    if (_remoteEndpoint.isNotEmpty) {
      try {
        final response = await _client
            .get(Uri.parse(_remoteEndpoint))
            .timeout(const Duration(seconds: 12));
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return _decode(response.body);
        }
        throw Exception('Server katalog merespons ${response.statusCode}.');
      } catch (_) {
        // Bila sumber daring tidak tersedia, gunakan katalog lokal sebagai cadangan.
      }
    }

    if (kIsWeb) {
      try {
        final response = await _client
            .get(Uri.base.resolve(_webAssetEndpoint))
            .timeout(const Duration(seconds: 8));
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return _decode(response.body);
        }
      } catch (_) {
        // Fallback ke asset bundle di bawah.
      }
    }

    final jsonText = await rootBundle.loadString('assets/data/products.json');
    return _decode(jsonText);
  }

  List<Product> _decode(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw const FormatException('Format katalog harus berupa JSON array.');
    }
    final products = decoded
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
    if (products.length != 8) {
      throw const FormatException('Katalog Wonka wajib berisi tepat 8 produk.');
    }
    return products;
  }

  void dispose() => _client.close();
}

