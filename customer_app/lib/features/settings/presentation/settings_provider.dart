import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../data/settings_models.dart';
import '../data/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return SettingsRepository(dioClient);
});

class SettingsState {
  final PrivacySettingsModel privacy;
  final SecuritySettingsModel security;
  final String language;
  final bool isLoading;

  SettingsState({
    this.privacy = const PrivacySettingsModel(),
    this.security = const SecuritySettingsModel(),
    this.language = 'English',
    this.isLoading = false,
  });

  SettingsState copyWith({
    PrivacySettingsModel? privacy,
    SecuritySettingsModel? security,
    String? language,
    bool? isLoading,
  }) {
    return SettingsState(
      privacy: privacy ?? this.privacy,
      security: security ?? this.security,
      language: language ?? this.language,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository) : super(SettingsState()) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true);
    try {
      final privacy = await _repository.getPrivacySettings();
      final security = await _repository.getSecuritySettings();
      state = state.copyWith(
        privacy: privacy,
        security: security,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void updateLanguage(String lang) {
    state = state.copyWith(language: lang);
  }

  void togglePrivacy(String type) async {
    final p = state.privacy;
    PrivacySettingsModel nextPrivacy;
    switch (type) {
      case 'visibility':
        nextPrivacy = p.copyWith(profileVisibility: !p.profileVisibility);
        break;
      case 'history':
        nextPrivacy = p.copyWith(orderHistoryVisibility: !p.orderHistoryVisibility);
        break;
      case 'hidePhone':
        nextPrivacy = p.copyWith(hidePhone: !p.hidePhone);
        break;
      case 'hideEmail':
        nextPrivacy = p.copyWith(hideEmail: !p.hideEmail);
        break;
      default:
        return;
    }
    state = state.copyWith(privacy: nextPrivacy);
    await _repository.updatePrivacySettings(nextPrivacy);
  }

  void toggleSecurity(String type) async {
    final s = state.security;
    SecuritySettingsModel nextSecurity;
    switch (type) {
      case 'biometric':
        nextSecurity = s.copyWith(biometricLogin: !s.biometricLogin);
        break;
      case 'pin':
        nextSecurity = s.copyWith(pinLock: !s.pinLock);
        break;
      case 'app':
        nextSecurity = s.copyWith(appLock: !s.appLock);
        break;
      default:
        return;
    }
    state = state.copyWith(security: nextSecurity);
    await _repository.updateSecuritySettings(nextSecurity);
  }

  Future<void> deleteAccount() async {
    await _repository.deleteAccount();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final repo = ref.read(settingsRepositoryProvider);
  return SettingsNotifier(repo);
});
