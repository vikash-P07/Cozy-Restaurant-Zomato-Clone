import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/logger.dart';

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

class PermissionService {
  Future<bool> requestLocationPermission() async {
    final status = await Permission.locationWhenInUse.request();
    logger.i('Location permission request status: $status');
    return status.isGranted;
  }

  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    logger.i('Camera permission request status: $status');
    return status.isGranted;
  }

  Future<bool> requestPhotosPermission() async {
    // For iOS and newer Android versions
    final status = await Permission.photos.request();
    logger.i('Photos permission request status: $status');
    return status.isGranted;
  }

  Future<bool> requestStoragePermission() async {
    final status = await Permission.storage.request();
    logger.i('Storage permission request status: $status');
    return status.isGranted;
  }

  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    logger.i('Notification permission request status: $status');
    return status.isGranted;
  }

  Future<bool> checkPermission(Permission permission) async {
    return await permission.isGranted;
  }

  Future<Map<Permission, PermissionStatus>> requestAllPermissions() async {
    final statuses = await [
      Permission.locationWhenInUse,
      Permission.camera,
      Permission.photos,
      Permission.notification,
    ].request();
    logger.i('All requested permissions statuses: $statuses');
    return statuses;
  }
}
