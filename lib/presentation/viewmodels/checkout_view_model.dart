import 'package:flutter/foundation.dart';

import '../../core/errors/failure.dart';
import '../../core/result.dart';
import '../../domain/entities/device_location.dart';
import '../../domain/entities/region.dart';
import '../../domain/repositories/device_services_repository.dart';
import '../../domain/repositories/region_repository.dart';
import '../../domain/usecases/get_regions.dart';
import '../../models/checkout_details.dart';
import '../../viewmodels/store_view_model.dart';

class CheckoutViewModel extends ChangeNotifier {
  CheckoutViewModel({
    required RegionRepository regions,
    required DeviceServicesRepository device,
    required StoreViewModel store,
  }) : this._(regions, device, store);

  CheckoutViewModel._(RegionRepository regions, this._device, this._store)
    : _getProvinces = GetProvinces(regions),
      _getRegencies = GetRegencies(regions),
      _getDistricts = GetDistricts(regions),
      _getVillages = GetVillages(regions);

  final DeviceServicesRepository _device;
  final StoreViewModel _store;
  final GetProvinces _getProvinces;
  final GetRegencies _getRegencies;
  final GetDistricts _getDistricts;
  final GetVillages _getVillages;

  List<Region> provinces = [];
  List<Region> regencies = [];
  List<Region> districts = [];
  List<Region> villages = [];
  Region? selectedProvince;
  Region? selectedRegency;
  Region? selectedDistrict;
  Region? selectedVillage;
  DeviceLocation? deviceLocation;
  SavedCheckoutProfile? savedProfile;
  bool isLoadingRegions = false;
  bool isGettingLocation = false;
  bool isSubmitting = false;
  String? errorMessage;
  String? infoMessage;

  bool get canRetryRegions =>
      provinces.isEmpty ||
      (selectedProvince != null && regencies.isEmpty) ||
      (selectedRegency != null && districts.isEmpty) ||
      (selectedDistrict != null && villages.isEmpty);

  Future<void> initialize() async {
    isLoadingRegions = true;
    errorMessage = null;
    notifyListeners();
    final saved = await _store.savedCheckoutProfile();
    savedProfile = saved;
    await _loadProvinces();
    if (saved != null) {
      selectedProvince = _find(
        provinces,
        saved.provinceCode,
        saved.provinceName,
      );
      if (selectedProvince != null) {
        await _loadRegencies(selectedProvince!.code);
        selectedRegency = _find(
          regencies,
          saved.regencyCode,
          saved.regencyName,
        );
      }

      if (selectedRegency != null) {
        await _loadDistricts(selectedRegency!.code);
        selectedDistrict = _find(
          districts,
          saved.districtCode,
          saved.districtName,
        );
      }

      if (selectedDistrict != null) {
        await _loadVillages(selectedDistrict!.code);
        selectedVillage = _find(villages, saved.villageCode, saved.villageName);
      }
      if (saved.latitude != null && saved.longitude != null) {
        deviceLocation = DeviceLocation(
          latitude: saved.latitude!,
          longitude: saved.longitude!,
          accuracyMeters: 0,
        );
      }
    }
    isLoadingRegions = false;
    notifyListeners();
  }

  Region? _find(List<Region> options, String code, String name) {
    for (final item in options) {
      if ((code.isNotEmpty && item.code == code) ||
          (name.isNotEmpty && item.name == name)) {
        return item;
      }
    }
    return null;
  }

  String _message(Object failure) =>
      failure is Failure ? failure.message : 'Gagal memuat data wilayah.';

  Future<void> _loadProvinces() async {
    final result = await _getProvinces();
    if (result is Success<List<Region>>) {
      provinces = result.data;
      errorMessage = null;
    } else if (result is Failed<List<Region>>) {
      errorMessage = _message(result.failure);
    }
  }

  Future<void> _loadRegencies(String code) async {
    final result = await _getRegencies(code);
    if (result is Success<List<Region>>) {
      regencies = result.data;
      errorMessage = null;
    } else if (result is Failed<List<Region>>) {
      errorMessage = _message(result.failure);
    }
  }

  Future<void> _loadDistricts(String code) async {
    final result = await _getDistricts(code);
    if (result is Success<List<Region>>) {
      districts = result.data;
      errorMessage = null;
    } else if (result is Failed<List<Region>>) {
      errorMessage = _message(result.failure);
    }
  }

  Future<void> _loadVillages(String code) async {
    final result = await _getVillages(code);
    if (result is Success<List<Region>>) {
      villages = result.data;
      errorMessage = null;
    } else if (result is Failed<List<Region>>) {
      errorMessage = _message(result.failure);
    }
  }

  Future<void> selectProvince(Region? region) async {
    selectedProvince = region;
    selectedRegency = null;
    selectedDistrict = null;
    selectedVillage = null;
    regencies = [];
    districts = [];
    villages = [];
    if (region != null) await _loadRegencies(region.code);
    notifyListeners();
  }

  Future<void> selectRegency(Region? region) async {
    selectedRegency = region;
    selectedDistrict = null;
    selectedVillage = null;
    districts = [];
    villages = [];
    if (region != null) await _loadDistricts(region.code);
    notifyListeners();
  }

  Future<void> selectDistrict(Region? region) async {
    selectedDistrict = region;
    selectedVillage = null;
    villages = [];
    if (region != null) await _loadVillages(region.code);
    notifyListeners();
  }

  void selectVillage(Region? region) {
    selectedVillage = region;
    notifyListeners();
  }

  Future<void> retryRegions() async {
    isLoadingRegions = true;
    errorMessage = null;
    notifyListeners();

    // Ulangi level yang gagal, tidak selalu memulai lagi dari provinsi.
    if (selectedDistrict != null) {
      await _loadVillages(selectedDistrict!.code);
    } else if (selectedRegency != null) {
      await _loadDistricts(selectedRegency!.code);
    } else if (selectedProvince != null) {
      await _loadRegencies(selectedProvince!.code);
    } else {
      await _loadProvinces();
    }

    isLoadingRegions = false;
    notifyListeners();
  }

  Future<DeviceLocation?> useCurrentLocation() async {
    isGettingLocation = true;
    deviceLocation = null;
    errorMessage = null;
    infoMessage = null;
    notifyListeners();
    final result = await _device.getCurrentLocation();
    if (result is Success<DeviceLocation>) {
      deviceLocation = result.data;
      infoMessage = 'Koordinat GPS berhasil diambil. Lengkapi detail alamat dan pilih wilayah pengiriman.';
    } else if (result is Failed<DeviceLocation>) {
      errorMessage = _message(result.failure);
    }
    isGettingLocation = false;
    notifyListeners();
    return deviceLocation;
  }

  Future<bool> submit(CheckoutDetails details) async {
    if (isSubmitting) return false;
    isSubmitting = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _store.checkout(details);
      isSubmitting = false;
      notifyListeners();
      return true;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      isSubmitting = false;
      notifyListeners();
      return false;
    }
  }
}

//