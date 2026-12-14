import 'dart:typed_data';

import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/errors/failure.dart';
import '../../core/result.dart';
import '../../domain/entities/device_location.dart';
import '../../domain/repositories/device_services_repository.dart';

/// Adapter plugin perangkat (P13). Izin diminta saat pengguna memakai fitur.
class DeviceServicesRepositoryImpl implements DeviceServicesRepository {
  DeviceServicesRepositoryImpl({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();
  final ImagePicker _imagePicker;

  @override
  Future<Result<DeviceLocation>> getCurrentLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const Failed<DeviceLocation>(
          PermissionFailure(
            'Layanan lokasi belum aktif. Aktifkan GPS/lokasi lalu coba lagi.',
          ),
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const Failed<DeviceLocation>(
          PermissionFailure(
            'Izin lokasi tidak diberikan. Anda tetap dapat mengisi alamat secara manual.',
          ),
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return Success<DeviceLocation>(
        DeviceLocation(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracyMeters: position.accuracy,
        ),
      );
    } catch (error) {
      return Failed<DeviceLocation>(
        DeviceFailure(
          'Lokasi tidak dapat diambil. Silakan isi alamat secara manual. ($error)',
        ),
      );
    }
  }

  @override
  Future<Result<Uint8List?>> pickProfilePhoto({required bool useCamera}) async {
    try {
      final file = await _imagePicker.pickImage(
        source: useCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 72,
        maxWidth: 900,
        maxHeight: 900,
      );
      if (file == null) return const Success<Uint8List?>(null);
      return Success<Uint8List?>(await file.readAsBytes());
    } catch (error) {
      return Failed<Uint8List?>(
        DeviceFailure(
          'Foto tidak dapat dipilih. Periksa izin kamera/galeri. ($error)',
        ),
      );
    }
  }
}

