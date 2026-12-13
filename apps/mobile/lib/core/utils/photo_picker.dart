import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../logger/app_logger.dart';

/// Where a photo comes from.
enum PhotoSource { camera, gallery }

/// Picks a photo and returns it as base64 (the server's format), or null when
/// cancelled or unavailable. The system picker is plugin UI, not a route.
abstract interface class PhotoPicker {
  Future<String?> pick(PhotoSource source);
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => DevicePhotoPicker());

class DevicePhotoPicker implements PhotoPicker {
  // Small enough for the server and the offline cache.
  static const double _maxSide = 720;
  static const int _quality = 75;

  @override
  Future<String?> pick(PhotoSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: switch (source) {
          PhotoSource.camera => ImageSource.camera,
          PhotoSource.gallery => ImageSource.gallery,
        },
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
      );
      if (file == null) return null;
      return base64Encode(await file.readAsBytes());
    } on Exception catch (error) {
      AppLogger.warn('Photo could not be picked', error);
      return null;
    }
  }
}
