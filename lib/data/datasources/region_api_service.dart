import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/region_api_model.dart';

/// REST API wilayah Indonesia.
///
/// Sumber utama memakai API JSON statis Emsifa yang dirancang untuk dipanggil
/// langsung dari aplikasi frontend. Kode wilayah Emsifa berbentuk bertingkat
/// dengan titik; saat memakai fallback KodeWilayah, titik dihilangkan agar cocok
/// dengan kode BPS yang digunakan API tersebut.
class RegionApiService {
  RegionApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _sources = <_RegionApiSource>[
    _RegionApiSource(
      baseUrl: 'https://www.emsifa.com/api-wilayah-indonesia/v2',
      usesJsonFiles: true,
    ),
    _RegionApiSource(
      baseUrl: 'https://api.kodewilayah.web.id',
      usesJsonFiles: false,
      compactDottedCodes: true,
    ),
  ];

  Future<List<RegionApiModel>> _get(String path) async {
    final errors = <String>[];

    for (final source in _sources) {
      final sourcePath = _pathForSource(source, path);
      final endpoint = source.usesJsonFiles
          ? '${source.baseUrl}/$sourcePath.json'
          : '${source.baseUrl}/$sourcePath';

      try {
        final response = await _client
            .get(
              Uri.parse(endpoint),
              headers: const {'Accept': 'application/json'},
            )
            .timeout(const Duration(seconds: 18));

        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception('HTTP ${response.statusCode}');
        }

        final decoded = jsonDecode(response.body);
        final rows = decoded is List
            ? decoded
            : decoded is Map<String, dynamic>
            ? decoded['data']
            : null;

        if (rows is! List) {
          throw const FormatException('Format daftar wilayah tidak valid.');
        }

        final regions = rows
            .whereType<Map<String, dynamic>>()
            .map(RegionApiModel.fromJson)
            .where((region) => region.code.isNotEmpty && region.name.isNotEmpty)
            .toList(growable: false);

        if (regions.isEmpty) {
          throw const FormatException('Daftar wilayah kosong dari sumber API.');
        }

        return regions;
      } catch (error) {
        errors.add('${source.baseUrl}: $error');
      }
    }

    throw Exception(
      'Semua sumber data wilayah gagal diakses. Periksa koneksi internet, '
      'lalu coba lagi. Detail: ${errors.join(' | ')}',
    );
  }

  String _pathForSource(_RegionApiSource source, String path) {
    final parts = path.split('/');
    if (parts.length < 2) return path;

    final code = parts.last;
    if (source.compactDottedCodes) {
      parts[parts.length - 1] = code.replaceAll('.', '');
    } else if (source.usesJsonFiles && !code.contains('.')) {
      // Bila request sebelumnya memakai fallback KodeWilayah, ubah kode
      // ringkas kembali ke format hierarkis Emsifa v2.
      if (code.length == 4) {
        parts[parts.length - 1] =
            '${code.substring(0, 2)}.${code.substring(2, 4)}';
      } else if (code.length == 6) {
        parts[parts.length - 1] =
            '${code.substring(0, 2)}.${code.substring(2, 4)}.${code.substring(4, 6)}';
      } else if (code.length == 10) {
        parts[parts.length - 1] =
            '${code.substring(0, 2)}.${code.substring(2, 4)}.${code.substring(4, 6)}.${code.substring(6, 10)}';
      }
    }
    return parts.join('/');
  }

  Future<List<RegionApiModel>> getProvinces() => _get('provinces');

  Future<List<RegionApiModel>> getRegencies(String provinceCode) =>
      _get('regencies/$provinceCode');

  Future<List<RegionApiModel>> getDistricts(String regencyCode) =>
      _get('districts/$regencyCode');

  Future<List<RegionApiModel>> getVillages(String districtCode) =>
      _get('villages/$districtCode');

  void dispose() => _client.close();
}

class _RegionApiSource {
  const _RegionApiSource({
    required this.baseUrl,
    required this.usesJsonFiles,
    this.compactDottedCodes = false,
  });

  final String baseUrl;
  final bool usesJsonFiles;
  final bool compactDottedCodes;
}


