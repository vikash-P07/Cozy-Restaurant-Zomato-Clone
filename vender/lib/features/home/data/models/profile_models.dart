class RestaurantProfileModel {
  final int id;
  final String name;
  final String status;
  final String? logo;
  final String? cuisineType;
  final String? city;
  final String? address;
  final String? ownerName;
  final String? ownerPhone;
  final String? ownerEmail;
  final int? deliveryTime;
  final double? distance;
  final String? contactNumber;
  final String? description;
  final RestaurantLocationModel? location;
  final BankAccountModel? bankAccount;
  final List<DocumentModel> documents;
  final List<ProfileImageModel> images;
  final RestaurantSettingModel? settings;

  RestaurantProfileModel({
    required this.id,
    required this.name,
    required this.status,
    this.logo,
    this.cuisineType,
    this.city,
    this.address,
    this.ownerName,
    this.ownerPhone,
    this.ownerEmail,
    this.deliveryTime,
    this.distance,
    this.contactNumber,
    this.description,
    this.location,
    this.bankAccount,
    required this.documents,
    required this.images,
    this.settings,
  });

  factory RestaurantProfileModel.fromJson(Map<String, dynamic> json) {
    List<dynamic> docsList = [];
    List<dynamic> imgsList = [];
    try { docsList = json['documents'] as List? ?? []; } catch (_) {}
    try { imgsList = json['images'] as List? ?? []; } catch (_) {}

    return RestaurantProfileModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      logo: json['logo']?.toString(),
      cuisineType: json['cuisine_type']?.toString(),
      city: json['city']?.toString(),
      address: json['address']?.toString(),
      ownerName: json['owner_name']?.toString(),
      ownerPhone: json['owner_phone']?.toString(),
      ownerEmail: json['owner_email']?.toString(),
      deliveryTime: int.tryParse(json['delivery_time']?.toString() ?? ''),
      distance: double.tryParse(json['distance']?.toString() ?? ''),
      contactNumber: json['contact_number']?.toString(),
      description: json['description']?.toString(),
      location: json['location'] != null && json['location'] is Map
          ? (() { try { return RestaurantLocationModel.fromJson(json['location'] as Map<String, dynamic>); } catch(_) { return null; } })()
          : null,
      bankAccount: json['bank_account'] != null && json['bank_account'] is Map
          ? (() { try { return BankAccountModel.fromJson(json['bank_account'] as Map<String, dynamic>); } catch(_) { return null; } })()
          : null,
      documents: docsList.map((e) {
        try { return DocumentModel.fromJson(e as Map<String, dynamic>); }
        catch(_) { return DocumentModel(documentType: '', documentPath: '', status: 'Pending'); }
      }).toList(),
      images: imgsList.map((e) {
        try { return ProfileImageModel.fromJson(e as Map<String, dynamic>); }
        catch(_) { return ProfileImageModel(id: 0, imagePath: '', imageType: 'gallery'); }
      }).toList(),
      settings: json['settings'] != null && json['settings'] is Map
          ? (() { try { return RestaurantSettingModel.fromJson(json['settings'] as Map<String, dynamic>); } catch(_) { return RestaurantSettingModel.defaults(); } })()
          : RestaurantSettingModel.defaults(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'logo': logo,
      'cuisine_type': cuisineType,
      'city': city,
      'address': address,
      'owner_name': ownerName,
      'owner_phone': ownerPhone,
      'owner_email': ownerEmail,
      'delivery_time': deliveryTime,
      'distance': distance,
      'contact_number': contactNumber,
      'description': description,
      'location': location?.toJson(),
      'bank_account': bankAccount?.toJson(),
      'documents': documents.map((e) => e.toJson()).toList(),
      'images': images.map((e) => e.toJson()).toList(),
      'settings': settings?.toJson(),
    };
  }
}

class RestaurantLocationModel {
  final double latitude;
  final double longitude;
  final String address;
  final String? city;
  final String? pincode;
  final double deliveryRadius;

  RestaurantLocationModel({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.city,
    this.pincode,
    required this.deliveryRadius,
  });

  factory RestaurantLocationModel.fromJson(Map<String, dynamic> json) {
    return RestaurantLocationModel(
      latitude: double.tryParse(json['latitude']?.toString() ?? '0') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '0') ?? 0.0,
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString(),
      pincode: json['pincode']?.toString(),
      deliveryRadius: double.tryParse(json['delivery_radius']?.toString() ?? '5') ?? 5.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'city': city,
      'pincode': pincode,
      'delivery_radius': deliveryRadius,
    };
  }
}

class BankAccountModel {
  final String accountName;
  final String accountNumber;
  final String ifscCode;
  final String? bankName;
  final String? upiId;
  final String status;

  BankAccountModel({
    required this.accountName,
    required this.accountNumber,
    required this.ifscCode,
    this.bankName,
    this.upiId,
    required this.status,
  });

  factory BankAccountModel.fromJson(Map<String, dynamic> json) {
    return BankAccountModel(
      accountName: json['account_name']?.toString() ?? '',
      accountNumber: json['account_number']?.toString() ?? '',
      ifscCode: json['ifsc_code']?.toString() ?? '',
      bankName: json['bank_name']?.toString(),
      upiId: json['upi_id']?.toString(),
      status: json['status']?.toString() ?? 'Pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'account_name': accountName,
      'account_number': accountNumber,
      'ifsc_code': ifscCode,
      'bank_name': bankName,
      'upi_id': upiId,
      'status': status,
    };
  }
}

class DocumentModel {
  final String documentType;
  final String documentPath;
  final String status;

  DocumentModel({
    required this.documentType,
    required this.documentPath,
    required this.status,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      documentType: json['document_type']?.toString() ?? '',
      documentPath: json['document_path']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'document_type': documentType,
      'document_path': documentPath,
      'status': status,
    };
  }
}

class ProfileImageModel {
  final int id;
  final String imagePath;
  final String imageType;

  ProfileImageModel({
    required this.id,
    required this.imagePath,
    required this.imageType,
  });

  factory ProfileImageModel.fromJson(Map<String, dynamic> json) {
    return ProfileImageModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      imagePath: json['image_path']?.toString() ?? '',
      imageType: json['image_type']?.toString() ?? 'gallery',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_path': imagePath,
      'image_type': imageType,
    };
  }
}

class RestaurantSettingModel {
  final bool acceptOrders;
  final bool autoAccept;
  final bool notificationsEnabled;
  final String language;
  final bool darkMode;

  RestaurantSettingModel({
    required this.acceptOrders,
    required this.autoAccept,
    required this.notificationsEnabled,
    required this.language,
    required this.darkMode,
  });

  factory RestaurantSettingModel.fromJson(Map<String, dynamic> json) {
    return RestaurantSettingModel(
      acceptOrders: json['accept_orders'] == 1 || json['accept_orders'] == true || json['accept_orders'] == '1',
      autoAccept: json['auto_accept'] == 1 || json['auto_accept'] == true || json['auto_accept'] == '1',
      notificationsEnabled: json['notifications_enabled'] == 1 || json['notifications_enabled'] == true || json['notifications_enabled'] == '1',
      language: json['language'] as String? ?? 'en',
      darkMode: json['dark_mode'] == 1 || json['dark_mode'] == true || json['dark_mode'] == '1',
    );
  }

  factory RestaurantSettingModel.defaults() {
    return RestaurantSettingModel(
      acceptOrders: true,
      autoAccept: false,
      notificationsEnabled: true,
      language: 'en',
      darkMode: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accept_orders': acceptOrders,
      'auto_accept': autoAccept,
      'notifications_enabled': notificationsEnabled,
      'language': language,
      'dark_mode': darkMode,
    };
  }
}
