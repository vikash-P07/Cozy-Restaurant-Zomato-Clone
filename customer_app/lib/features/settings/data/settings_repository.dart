import '../../../core/network/dio_client.dart';
import 'settings_models.dart';

class SettingsRepository {
  final DioClient _dioClient;

  SettingsRepository(this._dioClient);

  Future<PrivacySettingsModel> getPrivacySettings() async {
    try {
      final response = await _dioClient.get('/customer/privacy');
      return PrivacySettingsModel(
        profileVisibility: response.data['profile_visibility'] == true,
        orderHistoryVisibility: response.data['order_history_visibility'] == true,
        hidePhone: response.data['hide_phone'] == true,
        hideEmail: response.data['hide_email'] == true,
      );
    } catch (_) {
      return PrivacySettingsModel();
    }
  }

  Future<void> updatePrivacySettings(PrivacySettingsModel model) async {
    try {
      await _dioClient.put('/customer/privacy', data: {
        'profile_visibility': model.profileVisibility,
        'order_history_visibility': model.orderHistoryVisibility,
        'hide_phone': model.hidePhone,
        'hide_email': model.hideEmail,
      });
    } catch (_) {}
  }

  Future<SecuritySettingsModel> getSecuritySettings() async {
    try {
      final response = await _dioClient.get('/customer/security');
      return SecuritySettingsModel(
        biometricLogin: response.data['biometric_login'] == true,
        pinLock: response.data['pin_lock'] == true,
        appLock: response.data['app_lock'] == true,
      );
    } catch (_) {
      return SecuritySettingsModel();
    }
  }

  Future<void> updateSecuritySettings(SecuritySettingsModel model) async {
    try {
      await _dioClient.put('/customer/security', data: {
        'biometric_login': model.biometricLogin,
        'pin_lock': model.pinLock,
        'app_lock': model.appLock,
      });
    } catch (_) {}
  }

  Future<void> deleteAccount() async {
    try {
      await _dioClient.delete('/customer/account');
    } catch (_) {}
  }
}
