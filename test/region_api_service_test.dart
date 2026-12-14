import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wonka_store/data/datasources/region_api_service.dart';

void main() {
  group('RegionApiService', () {
    test('loads provinces from the static Emsifa JSON endpoint', () async {
      final client = MockClient((request) async {
        expect(
          request.url.toString(),
          'https://www.emsifa.com/api-wilayah-indonesia/v2/provinces.json',
        );
        return http.Response(
          jsonEncode({
            'data': [
              {'id': '64', 'name': 'Kalimantan Timur'},
            ],
            'meta': {'level': 1},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = RegionApiService(client: client);
      final regions = await service.getProvinces();

      expect(regions, hasLength(1));
      expect(regions.single.code, '64');
      expect(regions.single.name, 'Kalimantan Timur');
      service.dispose();
    });

    test(
      'normalizes compact BPS code when returning to Emsifa source',
      () async {
        final client = MockClient((request) async {
          expect(
            request.url.toString(),
            'https://www.emsifa.com/api-wilayah-indonesia/v2/regencies/31.71.json',
          );
          return http.Response(
            jsonEncode({
              'data': [
                {'id': '31.71.01', 'name': 'Kecamatan Contoh'},
              ],
              'meta': {'level': 3},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final service = RegionApiService(client: client);
        final regions = await service.getRegencies('3171');

        expect(regions.single.code, '31.71.01');
        service.dispose();
      },
    );

    test('falls back to KodeWilayah and compacts hierarchical codes', () async {
      final requestedUrls = <String>[];
      final client = MockClient((request) async {
        requestedUrls.add(request.url.toString());
        if (request.url.host == 'www.emsifa.com') {
          return http.Response('Unavailable', 503);
        }
        expect(request.url.host, 'api.kodewilayah.web.id');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {'code': 3171, 'name': 'Kota Jakarta Selatan'},
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = RegionApiService(client: client);
      final regions = await service.getRegencies('31.71');

      expect(
        requestedUrls,
        contains(
          'https://www.emsifa.com/api-wilayah-indonesia/v2/regencies/31.71.json',
        ),
      );
      expect(
        requestedUrls,
        contains('https://api.kodewilayah.web.id/regencies/3171'),
      );
      expect(regions.single.code, '3171');
      service.dispose();
    });
  });
}

