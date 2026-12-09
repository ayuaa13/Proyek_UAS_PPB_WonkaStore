import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../core/errors/failure.dart';
import '../../core/result.dart';
import '../../domain/repositories/device_services_repository.dart';
import '../../models/store_user.dart';
import '../../viewmodels/store_view_model.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._store, this._device) {
    _store.addListener(_relay);
  }

  final StoreViewModel _store;
  final DeviceServicesRepository _device;
  bool isSavingPhoto = false;
  String? message;

  StoreUser? get user => _store.currentUser;

  void _relay() => notifyListeners();

  Future<bool> choosePhoto({required bool useCamera}) async {
    if (isSavingPhoto) return false;
    isSavingPhoto = true;
    message = null;
    notifyListeners();
    try {
      final result = await _device.pickProfilePhoto(useCamera: useCamera);
      if (result is Success<Uint8List?>) {
        final bytes = result.data;
        if (bytes == null) return false;
        await _store.updateProfilePhoto(base64Encode(bytes));
        message = 'Foto profil berhasil diperbarui.';
        return true;
      }
      if (result is Failed<Uint8List?>) {
        message = result.failure is Failure
            ? (result.failure as Failure).message
            : 'Foto tidak dapat dipilih.';
      }
      return false;
    } catch (error) {
      message = 'Foto profil gagal disimpan. ($error)';
      return false;
    } finally {
      isSavingPhoto = false;
      notifyListeners();
    }
  }

  Future<void> removePhoto() async {
    try {
      await _store.updateProfilePhoto(null);
      message = 'Foto profil dihapus.';
    } catch (error) {
      message = 'Foto profil gagal dihapus. ($error)';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _store.removeListener(_relay);
    super.dispose();
  }
}
