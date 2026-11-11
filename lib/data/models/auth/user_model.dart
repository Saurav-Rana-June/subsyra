import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/infrastructure/environment/environment.dart';

/// User UI localization and appearance preferences.
class UserPreferencesModel {
  const UserPreferencesModel({
    this.language = 'en-US',
    this.timezone = 'IST',
    this.dateFormat = 'DD.MM.YYYY',
    this.theme = 'system',
  });

  final String language;
  final String timezone;
  final String dateFormat;
  final String theme;

  factory UserPreferencesModel.fromJson(Map<String, dynamic> json) {
    return UserPreferencesModel(
      language: json['language'] as String? ?? 'en-US',
      timezone: json['timezone'] as String? ?? 'IST',
      dateFormat: json['date_format'] as String? ?? 'DD.MM.YYYY',
      theme: json['theme'] as String? ?? 'system',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'language': language,
      'timezone': timezone,
      'date_format': dateFormat,
      'theme': theme,
    };
  }

  UserPreferencesModel copyWith({
    String? language,
    String? timezone,
    String? dateFormat,
    String? theme,
  }) {
    return UserPreferencesModel(
      language: language ?? this.language,
      timezone: timezone ?? this.timezone,
      dateFormat: dateFormat ?? this.dateFormat,
      theme: theme ?? this.theme,
    );
  }
}

/// User personal email/alert notification preferences.
class UserNotificationsModel {
  const UserNotificationsModel({
    this.securityAlerts = true,
    this.billingSummaries = true,
    this.paymentFailures = true,
    this.productUpdates = false,
    this.billingFrequency = 'weekly',
  });

  final bool securityAlerts;
  final bool billingSummaries;
  final bool paymentFailures;
  final bool productUpdates;
  final String billingFrequency;

  factory UserNotificationsModel.fromJson(Map<String, dynamic> json) {
    return UserNotificationsModel(
      securityAlerts: json['security_alerts'] as bool? ?? true,
      billingSummaries: json['billing_summaries'] as bool? ?? true,
      paymentFailures: json['payment_failures'] as bool? ?? true,
      productUpdates: json['product_updates'] as bool? ?? false,
      billingFrequency: json['billing_frequency'] as String? ?? 'weekly',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'security_alerts': securityAlerts,
      'billing_summaries': billingSummaries,
      'payment_failures': paymentFailures,
      'product_updates': productUpdates,
      'billing_frequency': billingFrequency,
    };
  }

  UserNotificationsModel copyWith({
    bool? securityAlerts,
    bool? billingSummaries,
    bool? paymentFailures,
    bool? productUpdates,
    String? billingFrequency,
  }) {
    return UserNotificationsModel(
      securityAlerts: securityAlerts ?? this.securityAlerts,
      billingSummaries: billingSummaries ?? this.billingSummaries,
      paymentFailures: paymentFailures ?? this.paymentFailures,
      productUpdates: productUpdates ?? this.productUpdates,
      billingFrequency: billingFrequency ?? this.billingFrequency,
    );
  }
}

/// Active authenticated device session model returned by `/api/users/me/sessions`.
class UserSessionItemModel {
  const UserSessionItemModel({
    required this.id,
    required this.device,
    this.ipAddress,
    required this.location,
    required this.lastActive,
    this.lastActiveAt,
    this.createdAt,
    required this.isCurrent,
  });

  final int id;
  final String device;
  final String? ipAddress;
  final String location;
  final String lastActive;
  final String? lastActiveAt;
  final String? createdAt;
  final bool isCurrent;

  factory UserSessionItemModel.fromJson(Map<String, dynamic> json) {
    return UserSessionItemModel(
      id: json['id'] as int? ?? 0,
      device: json['device'] as String? ?? 'Web Browser',
      ipAddress: json['ip_address'] as String?,
      location: json['location'] as String? ?? 'Unknown location',
      lastActive: json['last_active'] as String? ?? 'Active now',
      lastActiveAt: json['last_active_at'] as String?,
      createdAt: json['created_at'] as String?,
      isCurrent: json['is_current'] as bool? ?? false,
    );
  }
}

/// User profile model returned from Subsyra Backend (`/api/users/login` and `/api/users/me`).
class UserModel {
  final int id;
  final String fullName;
  final String? firstName;
  final String? lastName;
  final String? displayName;
  final String? jobTitle;
  final String emailAddress;
  final String countryCode;
  final String mobileNumber;
  final String? profilePicture;
  final int avatarToneIndex;
  final String? address;
  final UserRole role;
  final bool isEmailVerified;
  final String? pendingEmail;
  final bool twoFactorEnabled;
  final UserPreferencesModel preferences;
  final UserNotificationsModel notifications;

  UserModel({
    required this.id,
    required this.fullName,
    this.firstName,
    this.lastName,
    this.displayName,
    this.jobTitle,
    required this.emailAddress,
    this.countryCode = '+91',
    required this.mobileNumber,
    this.profilePicture,
    this.avatarToneIndex = 0,
    this.address,
    required this.role,
    this.isEmailVerified = true,
    this.pendingEmail,
    this.twoFactorEnabled = false,
    this.preferences = const UserPreferencesModel(),
    this.notifications = const UserNotificationsModel(),
  });

  bool get isAdmin => role.isAdmin;
  bool get isCustomer => role.isCustomer;

  /// Resolves relative backend upload paths like `/uploads/profile_pictures/...` against host.
  String? get resolvedProfilePictureUrl {
    final pic = profilePicture?.trim();
    if (pic == null || pic.isEmpty) return null;
    if (pic.startsWith('http://') || pic.startsWith('https://')) {
      return pic;
    }
    final apiBase = Environment.baseUrl;
    final hostBase = apiBase.endsWith('/api')
        ? apiBase.substring(0, apiBase.length - 4)
        : apiBase;
    return pic.startsWith('/') ? '$hostBase$pic' : '$hostBase/$pic';
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final prefsMap = json['preferences'] is Map<String, dynamic>
        ? json['preferences'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final notifMap = json['notifications'] is Map<String, dynamic>
        ? json['notifications'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return UserModel(
      id: json['id'] as int? ?? 0,
      fullName: json['full_name'] as String? ?? '',
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      displayName: json['display_name'] as String?,
      jobTitle: json['job_title'] as String?,
      emailAddress: json['email_address'] as String? ?? '',
      countryCode: json['country_code'] as String? ?? '+91',
      mobileNumber: json['mobile_number'] as String? ?? '',
      profilePicture: json['profile_picture'] as String?,
      avatarToneIndex: json['avatar_tone_index'] as int? ?? 0,
      address: json['address'] as String?,
      role: UserRole.fromString(json['role'] as String?),
      isEmailVerified: json['is_email_verified'] as bool? ?? true,
      pendingEmail: json['pending_email'] as String?,
      twoFactorEnabled: json['two_factor_enabled'] as bool? ?? false,
      preferences: UserPreferencesModel.fromJson(prefsMap),
      notifications: UserNotificationsModel.fromJson(notifMap),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'first_name': firstName,
      'last_name': lastName,
      'display_name': displayName,
      'job_title': jobTitle,
      'email_address': emailAddress,
      'country_code': countryCode,
      'mobile_number': mobileNumber,
      'profile_picture': profilePicture,
      'avatar_tone_index': avatarToneIndex,
      'address': address,
      'role': role.value.toUpperCase(),
      'is_email_verified': isEmailVerified,
      'pending_email': pendingEmail,
      'two_factor_enabled': twoFactorEnabled,
      'preferences': preferences.toJson(),
      'notifications': notifications.toJson(),
    };
  }
}
