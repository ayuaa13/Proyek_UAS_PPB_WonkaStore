import '../entities/region.dart';
import '../../core/result.dart';

abstract class RegionRepository {
  Future<Result<List<Region>>> getProvinces();
  Future<Result<List<Region>>> getRegencies(String provinceCode);
  Future<Result<List<Region>>> getDistricts(String regencyCode);
  Future<Result<List<Region>>> getVillages(String districtCode);
}

