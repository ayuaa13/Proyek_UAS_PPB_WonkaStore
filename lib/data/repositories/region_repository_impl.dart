import '../../core/errors/failure.dart';
import '../../core/result.dart';
import '../../domain/entities/region.dart';
import '../../domain/repositories/region_repository.dart';
import '../datasources/region_api_service.dart';
import '../models/region_api_model.dart';

class RegionRepositoryImpl implements RegionRepository {
  RegionRepositoryImpl(this.service);
  final RegionApiService service;

  Future<Result<List<Region>>> _map(Future<List<RegionApiModel>> Function() request) async {
    try {
      final models = await request();
      return Success<List<Region>>(models.map((model) => model.toEntity()).toList());
    } catch (_) {
      return Failed<List<Region>>(NetworkFailure(
        'Data wilayah belum dapat dimuat dari sumber utama maupun cadangan. Periksa koneksi internet, lalu tekan Coba lagi.',
      ));
    }
  }

  @override
  Future<Result<List<Region>>> getProvinces() => _map(service.getProvinces);
  @override
  Future<Result<List<Region>>> getRegencies(String provinceCode) => _map(() => service.getRegencies(provinceCode));
  @override
  Future<Result<List<Region>>> getDistricts(String regencyCode) => _map(() => service.getDistricts(regencyCode));
  @override
  Future<Result<List<Region>>> getVillages(String districtCode) => _map(() => service.getVillages(districtCode));
}
