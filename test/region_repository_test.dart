import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wonka_store/core/errors/failure.dart';
import 'package:wonka_store/core/result.dart';
import 'package:wonka_store/data/datasources/region_api_service.dart';
import 'package:wonka_store/data/datasources/region_cache_data_source.dart';
import 'package:wonka_store/data/models/region_api_model.dart';
import 'package:wonka_store/data/repositories/region_repository_impl.dart';
import 'package:wonka_store/domain/entities/region.dart';
import 'package:wonka_store/domain/repositories/region_repository.dart';
import 'package:wonka_store/domain/usecases/get_regions.dart';

void main() {
  group('RegionRepositoryImpl', () {
    test('returns REST data and stores a local cache copy', () async {
      final cache = MemoryRegionCache();
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode([
            {'id': '64', 'name': 'Kalimantan Timur'},
          ]),
          200,
          headers: {'content-type': 'application/json'},
        ),
      );
      final service = RegionApiService(client: client);
      final repository = RegionRepositoryImpl(service, cache: cache);

      final result = await repository.getProvinces();

      expect(result, isA<Success<List<Region>>>());
      expect(
        (result as Success<List<Region>>).data.single.name,
        'Kalimantan Timur',
      );
      expect(cache.savedKeys, contains('provinces'));
      service.dispose();
    });

    test('uses cached data when both REST sources are unavailable', () async {
      final cache = MemoryRegionCache()
        ..values['provinces'] = [
          const RegionApiModel(code: '64', name: 'Kalimantan Timur'),
        ];
      final client = MockClient((_) async => http.Response('Unavailable', 503));
      final service = RegionApiService(client: client);
      final repository = RegionRepositoryImpl(service, cache: cache);

      final result = await repository.getProvinces();

      expect(result, isA<Success<List<Region>>>());
      expect((result as Success<List<Region>>).data.single.code, '64');
      service.dispose();
    });

    test('returns a readable Failure if REST and cache both fail', () async {
      final cache = MemoryRegionCache()..readFailure = true;
      final client = MockClient((_) async => http.Response('Unavailable', 503));
      final service = RegionApiService(client: client);
      final repository = RegionRepositoryImpl(service, cache: cache);

      final result = await repository.getProvinces();

      expect(result, isA<Failed<List<Region>>>());
      final failure = (result as Failed<List<Region>>).failure;
      expect(failure, isA<NetworkFailure>());
      expect((failure as Failure).message, contains('koneksi internet'));
      service.dispose();
    });
  });

  test('GetProvinces delegates to the repository contract', () async {
    final fake = FakeRegionRepository();
    final result = await GetProvinces(fake)();

    expect(fake.provinceRequests, 1);
    expect(result, isA<Success<List<Region>>>());
    expect(
      (result as Success<List<Region>>).data.single.name,
      'Kalimantan Timur',
    );
  });
}

class MemoryRegionCache implements RegionCache {
  final Map<String, List<RegionApiModel>> values = {};
  final List<String> savedKeys = [];
  bool readFailure = false;

  @override
  Future<List<RegionApiModel>?> read(String key) async {
    if (readFailure) throw StateError('Cache unavailable');
    return values[key];
  }

  @override
  Future<void> write(String key, List<RegionApiModel> regions) async {
    values[key] = regions;
    savedKeys.add(key);
  }
}

class FakeRegionRepository implements RegionRepository {
  int provinceRequests = 0;

  @override
  Future<Result<List<Region>>> getProvinces() async {
    provinceRequests++;
    return const Success<List<Region>>([
      Region(code: '64', name: 'Kalimantan Timur'),
    ]);
  }

  @override
  Future<Result<List<Region>>> getRegencies(String provinceCode) async =>
      const Success<List<Region>>([]);

  @override
  Future<Result<List<Region>>> getDistricts(String regencyCode) async =>
      const Success<List<Region>>([]);

  @override
  Future<Result<List<Region>>> getVillages(String districtCode) async =>
      const Success<List<Region>>([]);
}

