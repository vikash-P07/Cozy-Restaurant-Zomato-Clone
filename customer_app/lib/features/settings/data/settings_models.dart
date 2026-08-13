class PrivacySettingsModel {
  final bool profileVisibility;
  final bool orderHistoryVisibility;
  final bool hidePhone;
  final bool hideEmail;

  const PrivacySettingsModel({
    this.profileVisibility = true,
    this.orderHistoryVisibility = true,
    this.hidePhone = false,
    this.hideEmail = false,
  });

  PrivacySettingsModel copyWith({
    bool? profileVisibility,
    bool? orderHistoryVisibility,
    bool? hidePhone,
    bool? hideEmail,
  }) {
    return PrivacySettingsModel(
      profileVisibility: profileVisibility ?? this.profileVisibility,
      orderHistoryVisibility: orderHistoryVisibility ?? this.orderHistoryVisibility,
      hidePhone: hidePhone ?? this.hidePhone,
      hideEmail: hideEmail ?? this.hideEmail,
    );
  }
}

class SecuritySettingsModel {
  final bool biometricLogin;
  final bool pinLock;
  final bool appLock;

  const SecuritySettingsModel({
    this.biometricLogin = false,
    this.pinLock = false,
    this.appLock = false,
  });

  SecuritySettingsModel copyWith({
    bool? biometricLogin,
    bool? pinLock,
    bool? appLock,
  }) {
    return SecuritySettingsModel(
      biometricLogin: biometricLogin ?? this.biometricLogin,
      pinLock: pinLock ?? this.pinLock,
      appLock: appLock ?? this.appLock,
    );
  }
}
