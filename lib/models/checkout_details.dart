class CheckoutDetails {
  const CheckoutDetails({
    required this.phone,
    required this.addressLine,
    required this.provinceCode,
    required this.provinceName,
    required this.regencyCode,
    required this.regencyName,
    required this.districtCode,
    required this.districtName,
    required this.villageCode,
    required this.villageName,
    required this.paymentMethod,
    this.latitude,
    this.longitude,
  });

  final String phone;
  final String addressLine;
  final String provinceCode;
  final String provinceName;
  final String regencyCode;
  final String regencyName;
  final String districtCode;
  final String districtName;
  final String villageCode;
  final String villageName;
  final String paymentMethod;
  final double? latitude;
  final double? longitude;

  String get fullAddress => '$addressLine, $villageName, $districtName, $regencyName, $provinceName';

  Map<String, Object?> toMap(int userId) => {
        'user_id': userId,
        'phone': phone,
        'address_line': addressLine,
        'province_code': provinceCode,
        'province_name': provinceName,
        'regency_code': regencyCode,
        'regency_name': regencyName,
        'district_code': districtCode,
        'district_name': districtName,
        'village_code': villageCode,
        'village_name': villageName,
        'payment_method': paymentMethod,
        'latitude': latitude,
        'longitude': longitude,
        'updated_at': DateTime.now().toIso8601String(),
      };
}

class SavedCheckoutProfile {
  const SavedCheckoutProfile({
    required this.phone,
    required this.addressLine,
    required this.provinceCode,
    required this.provinceName,
    required this.regencyCode,
    required this.regencyName,
    required this.districtCode,
    required this.districtName,
    required this.villageCode,
    required this.villageName,
    required this.paymentMethod,
    this.latitude,
    this.longitude,
  });

  final String phone;
  final String addressLine;
  final String provinceCode;
  final String provinceName;
  final String regencyCode;
  final String regencyName;
  final String districtCode;
  final String districtName;
  final String villageCode;
  final String villageName;
  final String paymentMethod;
  final double? latitude;
  final double? longitude;

  factory SavedCheckoutProfile.fromMap(Map<String, Object?> map) => SavedCheckoutProfile(
        phone: map['phone'] as String? ?? '',
        addressLine: map['address_line'] as String? ?? '',
        provinceCode: map['province_code'] as String? ?? '',
        provinceName: map['province_name'] as String? ?? '',
        regencyCode: map['regency_code'] as String? ?? '',
        regencyName: map['regency_name'] as String? ?? '',
        districtCode: map['district_code'] as String? ?? '',
        districtName: map['district_name'] as String? ?? '',
        villageCode: map['village_code'] as String? ?? '',
        villageName: map['village_name'] as String? ?? '',
        paymentMethod: map['payment_method'] as String? ?? 'Transfer Bank (Simulasi)',
        latitude: (map['latitude'] as num?)?.toDouble(),
        longitude: (map['longitude'] as num?)?.toDouble(),
      );
}
