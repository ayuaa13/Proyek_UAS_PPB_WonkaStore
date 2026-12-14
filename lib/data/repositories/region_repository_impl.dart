import '../../core/errors/failure.dart';
import '../../core/result.dart';
import '../../domain/entities/region.dart';
import '../../domain/repositories/region_repository.dart';
import '../datasources/region_api_service.dart';
import '../datasources/region_cache_data_source.dart';
import '../models/region_api_model.dart';

class RegionRepositoryImpl implements RegionRepository {
  RegionRepositoryImpl(this.service, {RegionCache? cache})
    : _cache = cache ?? RegionCacheDataSource();

  final RegionApiService service;
  final RegionCache _cache;

  Future<Result<List<Region>>> _map(
    String cacheKey,
    Future<List<RegionApiModel>> Function() request,
  ) async {
    try {
      final models = await request();
      // Kegagalan menyimpan cache tidak boleh menggagalkan data online.
      try {
        await _cache.write(cacheKey, models);
      } catch (_) {
        // Hasil dari REST tetap dapat ditampilkan walau penyimpanan cache gagal.
      }
      return Success<List<Region>>(
        models.map((model) => model.toEntity()).toList(),
      );
    } catch (_) {
      try {
        final cached = await _cache.read(cacheKey);
        if (cached != null && cached.isNotEmpty) {
          return Success<List<Region>>(
            cached.map((model) => model.toEntity()).toList(),
          );
        }
      } catch (_) {
        // Lanjutkan ke kegagalan jaringan yang dapat dijelaskan pada View.
      }
      return const Failed<List<Region>>(
        NetworkFailure(
          'Data wilayah tidak dapat dimuat. Periksa koneksi internet atau coba lagi.',
        ),
      );
    }
  }

  @override
  Future<Result<List<Region>>> getProvinces() =>
      _map('provinces', service.getProvinces);

  @override
  Future<Result<List<Region>>> getRegencies(String provinceCode) =>
      _map('regencies:$provinceCode', () => service.getRegencies(provinceCode));

  @override
  Future<Result<List<Region>>> getDistricts(String regencyCode) =>
      _map('districts:$regencyCode', () => service.getDistricts(regencyCode));

  @override
  Future<Result<List<Region>>> getVillages(String districtCode) =>
      _map('villages:$districtCode', () => service.getVillages(districtCode));
}

