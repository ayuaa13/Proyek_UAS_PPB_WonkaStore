import '../entities/region.dart';
import '../repositories/region_repository.dart';
import '../../core/result.dart';

class GetProvinces {
  const GetProvinces(this.repository);
  final RegionRepository repository;
  Future<Result<List<Region>>> call() => repository.getProvinces();
}

class GetRegencies {
  const GetRegencies(this.repository);
  final RegionRepository repository;
  Future<Result<List<Region>>> call(String provinceCode) =>
      repository.getRegencies(provinceCode);
}

class GetDistricts {
  const GetDistricts(this.repository);
  final RegionRepository repository;
  Future<Result<List<Region>>> call(String regencyCode) =>
      repository.getDistricts(regencyCode);
}


class GetVillages {
  const GetVillages(this.repository);
  final RegionRepository repository;
  Future<Result<List<Region>>> call(String districtCode) =>
      repository.getVillages(districtCode);
}
