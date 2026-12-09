import '../../domain/entities/region.dart';

class RegionApiModel {
  const RegionApiModel({required this.code, required this.name});

  final String code;
  final String name;

  factory RegionApiModel.fromJson(Map<String, dynamic> json) => RegionApiModel(
        code: (json['code'] ?? json['id'] ?? '').toString(),
        name: (json['name'] ?? json['nama'] ?? '').toString(),
      );

  Region toEntity() => Region(code: code, name: name);
}
