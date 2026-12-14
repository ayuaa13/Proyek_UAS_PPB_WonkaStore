import 'dart:typed_data';

import '../../core/result.dart';
import '../entities/device_location.dart';

abstract class DeviceServicesRepository {
  Future<Result<DeviceLocation>> getCurrentLocation();
  Future<Result<Uint8List?>> pickProfilePhoto({required bool useCamera});
}

