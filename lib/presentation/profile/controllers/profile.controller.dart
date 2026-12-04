import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:subsyra/config.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/data/services/auth_service.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/modals/custom.image.crop.modal.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Selected local image payload returned by the device file picker.
class PickedAvatarData {
  const PickedAvatarData({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;
}

/// Active device session model displayed in [SessionsTabView].
class ProfileSessionModel {
  final int id;
  final String device;
  final String location;
  final String lastActive;
  final bool isCurrent;

  const ProfileSessionModel({
    required this.id,
    required this.device,
    required this.location,
    required this.lastActive,
    required this.isCurrent,
  });

  factory ProfileSessionModel.fromDto(UserSessionItemModel dto) {
    return ProfileSessionModel(
      id: dto.id,
      device: dto.device,
      location: dto.location,
      lastActive: dto.lastActive,
      isCurrent: dto.isCurrent,
    );
  }
}

/// Controller managing all user profile states, preferences, credentials,
/// 2FA, active sessions, data export, and account deletion via [AuthService].
class ProfileController extends GetxController {
  ProfileController({
    AuthService? authService,
    Future<PickedAvatarData?> Function()? imagePicker,
    Future<Uint8List?> Function(BuildContext context, Uint8List bytes)?
        imageCropper,
  })  : _authService = authService ?? AuthService(),
        _hasCustomService = authService != null,
        _imagePicker = imagePicker,
        _imageCropper = imageCropper;

  final AuthService _authService;
  final bool _hasCustomService;
  final Future<PickedAvatarData?> Function()? _imagePicker;
  final Future<Uint8List?> Function(BuildContext context, Uint8List bytes)?
      _imageCropper;

  // Navigation tabs
  final RxString selectedTab = 'general'.obs;

  // Unsaved changes & loading flags (per editable section)
  final RxBool isGeneralDirty = false.obs;
  final RxBool isPreferencesDirty = false.obs;
  final RxBool isNotificationsDirty = false.obs;
  final RxBool isSavingProfile = false.obs;
  final RxBool isSavingPreferences = false.obs;
  final RxBool isSavingNotifications = false.obs;
  final RxBool isUpdatingPassword = false.obs;
  final RxBool isLoadingSessions = false.obs;
  final RxBool isDeletingAccount = false.obs;
  final RxBool isExportingData = false.obs;

  // In-app alert notice
  final RxnString noticeMessage = RxnString(null);
  final RxBool isNoticeSuccess = true.obs;

  // ---------------------------------------------------------------------------
  // Personal Info State
  // ---------------------------------------------------------------------------
  late final TextEditingController firstNameController;
  late final TextEditingController lastNameController;
  late final TextEditingController displayNameController;
  late final TextEditingController jobTitleController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;

  final RxString countryCode = '+91'.obs;
  String savedEmail = 'saurav@subsyra.example';
  final RxBool isEmailVerified = true.obs;
  final RxBool isEmailChanged = false.obs;
  UserModel? _savedSnapshot;
  Worker? _userWorker;
  bool _isHydrating = false;

  bool get emailChanged => isEmailChanged.value;
  bool get _hasLiveBackend =>
      !AppConfig.prototypeMode && (_hasCustomService || AppMethod.hasToken());

  // Email verification modal state
  final RxBool isVerifyEmailModalOpen = false.obs;
  late final TextEditingController emailVerifyTokenController;
  final RxString emailVerifyError = ''.obs;

  // ---------------------------------------------------------------------------
  // Avatar State
  // ---------------------------------------------------------------------------
  final RxBool hasCustomPhoto = false.obs;
  final RxnString profilePictureUrl = RxnString(null);
  final Rxn<Uint8List> localAvatarBytes = Rxn<Uint8List>(null);
  final RxInt avatarToneIndex = 0.obs;

  static const List<List<Color>> avatarTones = [
    [AppColors.lightInputBackground, AppColors.textPrimaryLight],
    [AppColors.warningContainer, AppColors.warningText],
    [AppColors.infoContainer, AppColors.infoText],
    [AppColors.successContainer, AppColors.successText],
    [AppColors.accentPurpleContainer, AppColors.accentPurpleText],
  ];

  Color get avatarBgColor =>
      avatarTones[avatarToneIndex.value % avatarTones.length][0];
  Color get avatarFgColor =>
      avatarTones[avatarToneIndex.value % avatarTones.length][1];

  String get initials {
    final first = firstNameController.text.trim();
    final last = lastNameController.text.trim();
    final fChar = first.isNotEmpty ? first[0] : '';
    final lChar = last.isNotEmpty ? last[0] : '';
    final res = '$fChar$lChar'.toUpperCase();
    return res.isNotEmpty ? res : 'U';
  }

  String get fullName {
    final first = firstNameController.text.trim();
    final last = lastNameController.text.trim();
    final res = '$first $last'.trim();
    return res.isNotEmpty ? res : 'Your name';
  }

  // ---------------------------------------------------------------------------
  // Security & Credentials State
  // ---------------------------------------------------------------------------
  late final TextEditingController currentPasswordController;
  late final TextEditingController newPasswordController;
  late final TextEditingController confirmPasswordController;

  final RxBool showCurrentPassword = false.obs;
  final RxBool showNewPassword = false.obs;
  final RxBool showConfirmPassword = false.obs;
  final RxString passwordError = ''.obs;

  final RxBool twoFactorEnabled = false.obs;
  final RxBool codesOpen = false.obs;
  final RxInt remainingRecoveryCodes = 0.obs;
  final RxList<String> recoveryCodes = <String>[].obs;

  // 2FA setup / disable modals
  final RxBool isTwoFactorSetupOpen = false.obs;
  final RxBool isTwoFactorDisableOpen = false.obs;
  final RxString pendingTwoFactorSecret = ''.obs;
  final RxString pendingTwoFactorUri = ''.obs;
  final RxString twoFactorModalError = ''.obs;
  late final TextEditingController twoFactorCodeController;
  late final TextEditingController twoFactorDisablePasswordController;

  int get passwordStrengthScore {
    final np = newPasswordController.text;
    if (np.isEmpty) return 0;
    int score = 0;
    if (np.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(np) && RegExp(r'[a-z]').hasMatch(np)) score++;
    if (RegExp(r'[0-9]').hasMatch(np)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(np)) score++;
    return score == 0 ? 1 : score;
  }

  String get passwordStrengthText {
    final np = newPasswordController.text;
    if (np.isEmpty) return 'Enter a new password';
    switch (passwordStrengthScore) {
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return 'Weak';
    }
  }

  Color get passwordStrengthColor {
    final np = newPasswordController.text;
    if (np.isEmpty) return AppColors.lightBorder;
    switch (passwordStrengthScore) {
      case 1:
        return AppColors.dangerText;
      case 2:
        return AppColors.warningText;
      case 3:
        return AppColors.infoText;
      case 4:
        return AppColors.successText;
      default:
        return AppColors.lightBorder;
    }
  }

  // ---------------------------------------------------------------------------
  // Preferences & Localization State
  // ---------------------------------------------------------------------------
  final RxString selectedLanguage = 'en-US'.obs;
  final RxString selectedTimeZone = 'IST'.obs;
  final RxString selectedDateFormat = 'DD.MM.YYYY'.obs;
  final RxString selectedTheme = 'light'.obs;

  String get datePreview {
    switch (selectedDateFormat.value) {
      case 'DD/MM/YYYY':
        return '02/11/2026';
      case 'MM/DD/YYYY':
        return '11/02/2026';
      case 'YYYY-MM-DD':
        return '2026-11-02';
      case 'DD.MM.YYYY':
      default:
        return '02.11.2026';
    }
  }

  String get timePreview {
    switch (selectedTimeZone.value) {
      case 'UTC':
        return '2:32 PM UTC';
      case 'EST':
        return '9:32 AM EST';
      case 'IST':
      default:
        return '8:02 PM IST';
    }
  }

  // ---------------------------------------------------------------------------
  // Notifications State
  // ---------------------------------------------------------------------------
  final RxBool securityAlerts = true.obs;
  final RxBool billingSummaries = true.obs;
  final RxBool paymentFailures = true.obs;
  final RxBool productUpdates = false.obs;
  final RxString billingFrequency = 'weekly'.obs;

  // ---------------------------------------------------------------------------
  // Sessions & Devices State
  // ---------------------------------------------------------------------------
  final RxList<ProfileSessionModel> sessions = <ProfileSessionModel>[].obs;

  // ---------------------------------------------------------------------------
  // Danger Zone & Account Deletion State
  // ---------------------------------------------------------------------------
  final RxBool isDeleteModalOpen = false.obs;
  late final TextEditingController deletePasswordController;
  final RxString deletePasswordError = ''.obs;
  final RxnString lastExportedJson = RxnString(null);

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------
  @override
  void onInit() {
    super.onInit();

    final user = Get.isRegistered<GlobalController>()
        ? GlobalController.to.currentUser.value
        : null;
    _savedSnapshot = user;

    firstNameController = TextEditingController();
    lastNameController = TextEditingController();
    displayNameController = TextEditingController();
    jobTitleController = TextEditingController();
    emailController = TextEditingController();
    phoneController = TextEditingController();

    currentPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    deletePasswordController = TextEditingController();
    emailVerifyTokenController = TextEditingController();
    twoFactorCodeController = TextEditingController();
    twoFactorDisablePasswordController = TextEditingController();

    if (user != null) {
      _populateFromUser(user);
    } else {
      _populateDefaults();
    }

    firstNameController.addListener(_markGeneralDirty);
    lastNameController.addListener(_markGeneralDirty);
    displayNameController.addListener(_markGeneralDirty);
    jobTitleController.addListener(_markGeneralDirty);
    emailController.addListener(_onEmailChanged);
    phoneController.addListener(_markGeneralDirty);

    if (Get.isRegistered<GlobalController>()) {
      _userWorker = ever<UserModel?>(GlobalController.to.currentUser, (updatedUser) {
        if (updatedUser != null && !_hasUnsavedSection) {
          _populateFromUser(updatedUser);
        }
      });
    }

    if (_hasLiveBackend) {
      loadProfileAndSecurity();
    }
  }

  Future<void> loadProfileAndSecurity() async {
    final userRes = await _authService.getCurrentUser();
    if (userRes != null && userRes.success && userRes.data != null) {
      if (Get.isRegistered<GlobalController>()) {
        await GlobalController.to.syncCurrentUser(userRes.data!);
      }
      if (!_hasUnsavedSection) {
        _populateFromUser(userRes.data!);
      }
    }
    await Future.wait([
      loadSessions(),
      if (twoFactorEnabled.value) loadRecoveryCodesSummary(),
    ]);
  }

  void _populateDefaults() {
    _isHydrating = true;
    savedEmail = 'saurav@subsyra.example';
    firstNameController.text = 'Saurav';
    lastNameController.text = 'Kumar';
    displayNameController.text = 'Saurav K.';
    jobTitleController.text = 'Platform Admin';
    emailController.text = savedEmail;
    phoneController.text = '90000 00000';
    countryCode.value = '+91';
    isEmailVerified.value = true;
    isEmailChanged.value = false;
    hasCustomPhoto.value = false;
    profilePictureUrl.value = null;
    avatarToneIndex.value = 0;
    twoFactorEnabled.value = false;
    _clearSectionDirty();
    _isHydrating = false;
  }

  void _populateFromUser(UserModel user) {
    _isHydrating = true;
    _savedSnapshot = user;
    savedEmail = user.emailAddress;

    final nameParts =
        user.fullName.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    final fallbackFirst = nameParts.isNotEmpty ? nameParts.first : '';
    final fallbackLast = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    firstNameController.text =
        (user.firstName != null && user.firstName!.isNotEmpty)
            ? user.firstName!
            : fallbackFirst;
    lastNameController.text = user.lastName ?? fallbackLast;
    displayNameController.text =
        (user.displayName != null && user.displayName!.isNotEmpty)
            ? user.displayName!
            : user.fullName;
    jobTitleController.text =
        (user.jobTitle != null && user.jobTitle!.isNotEmpty)
            ? user.jobTitle!
            : (user.isAdmin ? 'Platform Admin' : 'Subscriber');
    emailController.text = user.emailAddress;
    phoneController.text = user.mobileNumber;
    countryCode.value = user.countryCode;

    isEmailVerified.value = user.isEmailVerified;
    isEmailChanged.value = false;

    avatarToneIndex.value = user.avatarToneIndex;
    profilePictureUrl.value = user.resolvedProfilePictureUrl;
    hasCustomPhoto.value =
        profilePictureUrl.value != null || user.avatarToneIndex > 0;

    twoFactorEnabled.value = user.twoFactorEnabled;

    selectedLanguage.value = user.preferences.language;
    selectedTimeZone.value = user.preferences.timezone;
    selectedDateFormat.value = user.preferences.dateFormat;
    selectedTheme.value = 'light';

    securityAlerts.value = user.notifications.securityAlerts;
    billingSummaries.value = user.notifications.billingSummaries;
    paymentFailures.value = user.notifications.paymentFailures;
    productUpdates.value = user.notifications.productUpdates;
    billingFrequency.value = user.notifications.billingFrequency;

    _clearSectionDirty();
    _isHydrating = false;
  }

  bool get _hasUnsavedSection =>
      isGeneralDirty.value ||
      isPreferencesDirty.value ||
      isNotificationsDirty.value;

  void _clearSectionDirty() {
    isGeneralDirty.value = false;
    isPreferencesDirty.value = false;
    isNotificationsDirty.value = false;
  }

  void _markGeneralDirty() {
    if (_isHydrating) return;
    isGeneralDirty.value = true;
  }

  UserModel _copyUser(
    UserModel user, {
    UserPreferencesModel? preferences,
    UserNotificationsModel? notifications,
  }) {
    return UserModel(
      id: user.id,
      fullName: user.fullName,
      firstName: user.firstName,
      lastName: user.lastName,
      displayName: user.displayName,
      jobTitle: user.jobTitle,
      emailAddress: user.emailAddress,
      countryCode: user.countryCode,
      mobileNumber: user.mobileNumber,
      profilePicture: user.profilePicture,
      avatarToneIndex: user.avatarToneIndex,
      address: user.address,
      role: user.role,
      isEmailVerified: user.isEmailVerified,
      pendingEmail: user.pendingEmail,
      twoFactorEnabled: user.twoFactorEnabled,
      preferences: preferences ?? user.preferences,
      notifications: notifications ?? user.notifications,
    );
  }

  void _restoreGeneralFromSnapshot() {
    final user = _savedSnapshot;
    if (user == null) {
      _populateDefaults();
      return;
    }
    _isHydrating = true;
    final nameParts = user.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    final fallbackFirst = nameParts.isNotEmpty ? nameParts.first : '';
    final fallbackLast =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    firstNameController.text =
        (user.firstName != null && user.firstName!.isNotEmpty)
            ? user.firstName!
            : fallbackFirst;
    lastNameController.text = user.lastName ?? fallbackLast;
    displayNameController.text =
        (user.displayName != null && user.displayName!.isNotEmpty)
            ? user.displayName!
            : user.fullName;
    jobTitleController.text =
        (user.jobTitle != null && user.jobTitle!.isNotEmpty)
            ? user.jobTitle!
            : (user.isAdmin ? 'Platform Admin' : 'Subscriber');
    emailController.text = user.emailAddress;
    phoneController.text = user.mobileNumber;
    countryCode.value = user.countryCode;
    isEmailVerified.value = user.isEmailVerified;
    isEmailChanged.value = false;
    avatarToneIndex.value = user.avatarToneIndex;
    profilePictureUrl.value = user.resolvedProfilePictureUrl;
    hasCustomPhoto.value =
        profilePictureUrl.value != null || user.avatarToneIndex > 0;
    isGeneralDirty.value = false;
    _isHydrating = false;
  }

  void _restorePreferencesFromSnapshot() {
    final prefs = _savedSnapshot?.preferences;
    _isHydrating = true;
    selectedLanguage.value = prefs?.language ?? 'en-US';
    selectedTimeZone.value = prefs?.timezone ?? 'IST';
    selectedDateFormat.value = prefs?.dateFormat ?? 'DD.MM.YYYY';
    selectedTheme.value = 'light';
    isPreferencesDirty.value = false;
    _isHydrating = false;
  }

  void _restoreNotificationsFromSnapshot() {
    final notes = _savedSnapshot?.notifications;
    _isHydrating = true;
    securityAlerts.value = notes?.securityAlerts ?? true;
    billingSummaries.value = notes?.billingSummaries ?? true;
    paymentFailures.value = notes?.paymentFailures ?? true;
    productUpdates.value = notes?.productUpdates ?? false;
    billingFrequency.value = notes?.billingFrequency ?? 'weekly';
    isNotificationsDirty.value = false;
    _isHydrating = false;
  }

  void _onEmailChanged() {
    if (_isHydrating) return;
    isEmailChanged.value = emailController.text.trim() != savedEmail;
    _markGeneralDirty();
  }

  @override
  void onClose() {
    _userWorker?.dispose();
    firstNameController.removeListener(_markGeneralDirty);
    lastNameController.removeListener(_markGeneralDirty);
    displayNameController.removeListener(_markGeneralDirty);
    jobTitleController.removeListener(_markGeneralDirty);
    emailController.removeListener(_onEmailChanged);
    phoneController.removeListener(_markGeneralDirty);

    final controllers = [
      firstNameController,
      lastNameController,
      displayNameController,
      jobTitleController,
      emailController,
      phoneController,
      currentPasswordController,
      newPasswordController,
      confirmPasswordController,
      deletePasswordController,
      emailVerifyTokenController,
      twoFactorCodeController,
      twoFactorDisablePasswordController,
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in controllers) {
        c.dispose();
      }
    });

    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // Action Handlers
  // ---------------------------------------------------------------------------
  void selectTab(String tabKey) {
    selectedTab.value = tabKey;
    if (tabKey == 'sessions' && _hasLiveBackend && sessions.isEmpty) {
      loadSessions();
    }
  }

  void showNotice(String message, {bool isSuccess = true}) {
    noticeMessage.value = message;
    isNoticeSuccess.value = isSuccess;
    if (isSuccess) {
      CustomSnackbar.showSuccess(message: message);
    } else {
      CustomSnackbar.showInfo(message: message);
    }
  }

  void dismissNotice() {
    noticeMessage.value = null;
  }

  void changeAvatar() {
    hasCustomPhoto.value = true;
    avatarToneIndex.value = (avatarToneIndex.value + 1) % avatarTones.length;
    if (avatarToneIndex.value == 0) {
      avatarToneIndex.value = 1;
    }
    isGeneralDirty.value = true;
    showNotice('Avatar tone updated. Click Save changes to persist.', isSuccess: true);
  }

  /// Opens local computer image picker, launches crop modal, and uploads result.
  Future<void> pickAndCropAvatar(BuildContext context) async {
    final picked = await (_imagePicker ?? _defaultPickLocalImage)();
    if (picked == null || !context.mounted) return;

    final cropFn = _imageCropper ??
        (ctx, bytes) => CustomImageCropModal.show(
              ctx,
              imageBytes: bytes,
            );
    final croppedBytes = await cropFn(context, picked.bytes);
    if (croppedBytes == null || croppedBytes.isEmpty) return;

    if (croppedBytes.length > 5 * 1024 * 1024) {
      showNotice('Selected image exceeds the 5 MB upload limit.', isSuccess: false);
      return;
    }

    final keptOriginal = identical(croppedBytes, picked.bytes);
    final filename = keptOriginal ? picked.filename : 'avatar.png';
    final mimeType = keptOriginal ? picked.mimeType : 'image/png';

    localAvatarBytes.value = croppedBytes;
    if (Get.isRegistered<GlobalController>()) {
      GlobalController.to.localAvatarBytes.value = croppedBytes;
    }
    await uploadAvatarBytes(
      bytes: croppedBytes,
      filename: filename,
      mimeType: mimeType,
    );
  }

  Future<PickedAvatarData?> _defaultPickLocalImage() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return null;

      final pickedFile = result.files.first;
      final rawBytes = pickedFile.bytes;
      final Uint8List bytes = (rawBytes != null && rawBytes.isNotEmpty)
          ? rawBytes
          : await pickedFile.xFile.readAsBytes();
      if (bytes.isEmpty) {
        showNotice('Could not read the selected image file.', isSuccess: false);
        return null;
      }

      final filename = pickedFile.name.trim().isNotEmpty
          ? pickedFile.name.trim()
          : 'avatar.png';
      return PickedAvatarData(
        bytes: bytes,
        filename: filename,
        mimeType: _resolveImageMime(filename),
      );
    } catch (_) {
      showNotice('Unable to open the local image picker.', isSuccess: false);
      return null;
    }
  }

  String _resolveImageMime(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/png';
  }

  /// Uploads raw image bytes to POST /api/users/me/profile-picture.
  Future<void> uploadAvatarBytes({
    required List<int> bytes,
    required String filename,
    required String mimeType,
  }) async {
    if (!_hasLiveBackend) {
      hasCustomPhoto.value = true;
      showNotice('Avatar updated.', isSuccess: true);
      return;
    }

    isSavingProfile.value = true;
    try {
      final res = await _authService.uploadProfilePicture(
        bytes: bytes,
        filename: filename,
        mimeType: mimeType,
      );
      if (res.success && res.data != null) {
        if (res.data!.resolvedProfilePictureUrl != null) {
          localAvatarBytes.value = null;
        }
        if (Get.isRegistered<GlobalController>()) {
          await GlobalController.to.syncCurrentUser(res.data!);
        }
        _populateFromUser(res.data!);
        showNotice(res.message ?? 'Profile picture uploaded.', isSuccess: true);
      } else {
        showNotice(res.message ?? 'Failed to upload avatar.', isSuccess: false);
      }
    } finally {
      isSavingProfile.value = false;
    }
  }

  Future<void> removeAvatar() async {
    if (!_hasLiveBackend) {
      hasCustomPhoto.value = false;
      localAvatarBytes.value = null;
      if (Get.isRegistered<GlobalController>()) {
        GlobalController.to.localAvatarBytes.value = null;
      }
      profilePictureUrl.value = null;
      avatarToneIndex.value = 0;
      isGeneralDirty.value = true;
      showNotice('Custom avatar removed.', isSuccess: true);
      return;
    }

    if (profilePictureUrl.value == null &&
        localAvatarBytes.value == null &&
        avatarToneIndex.value == 0) {
      showNotice('No custom photo to remove.', isSuccess: false);
      return;
    }

    isSavingProfile.value = true;
    try {
      localAvatarBytes.value = null;
      if (Get.isRegistered<GlobalController>()) {
        GlobalController.to.localAvatarBytes.value = null;
      }
      final res = await _authService.deleteProfilePicture();
      if (res.success && res.data != null) {
        if (Get.isRegistered<GlobalController>()) {
          await GlobalController.to.syncCurrentUser(res.data!);
        }
        _populateFromUser(res.data!);
        showNotice(res.message ?? 'Profile picture deleted.', isSuccess: true);
      } else {
        showNotice(res.message ?? 'Failed to remove avatar.', isSuccess: false);
      }
    } finally {
      isSavingProfile.value = false;
    }
  }

  Future<void> saveGeneral() async {
    if (!_hasLiveBackend) {
      isGeneralDirty.value = false;
      if (emailChanged) {
        isEmailVerified.value = false;
        showNotice(
          'Profile saved. Verification link sent to ${emailController.text.trim()}.',
          isSuccess: true,
        );
        return;
      }
      showNotice('Profile saved successfully.', isSuccess: true);
      return;
    }

    isSavingProfile.value = true;
    try {
      final payload = <String, dynamic>{
        'first_name': firstNameController.text.trim(),
        'last_name': lastNameController.text.trim(),
        'display_name': displayNameController.text.trim(),
        'job_title': jobTitleController.text.trim(),
        'email_address': emailController.text.trim(),
        'country_code': countryCode.value,
        'mobile_number': phoneController.text.trim(),
        'avatar_tone_index': avatarToneIndex.value,
      };

      final res = await _authService.updateProfile(payload);
      if (res.success && res.data != null) {
        final keepPrefs = isPreferencesDirty.value
            ? UserPreferencesModel(
                language: selectedLanguage.value,
                timezone: selectedTimeZone.value,
                dateFormat: selectedDateFormat.value,
                theme: 'light',
              )
            : null;
        final keepNotes = isNotificationsDirty.value
            ? UserNotificationsModel(
                securityAlerts: securityAlerts.value,
                billingSummaries: billingSummaries.value,
                paymentFailures: paymentFailures.value,
                productUpdates: productUpdates.value,
                billingFrequency: billingFrequency.value,
              )
            : null;
        final merged = _copyUser(
          res.data!,
          preferences: keepPrefs,
          notifications: keepNotes,
        );
        if (Get.isRegistered<GlobalController>()) {
          await GlobalController.to.syncCurrentUser(
            keepPrefs == null && keepNotes == null ? res.data! : merged,
          );
        }
        _populateFromUser(res.data!);
        if (keepPrefs != null) {
          selectedLanguage.value = keepPrefs.language;
          selectedTimeZone.value = keepPrefs.timezone;
          selectedDateFormat.value = keepPrefs.dateFormat;
          isPreferencesDirty.value = true;
        }
        if (keepNotes != null) {
          securityAlerts.value = keepNotes.securityAlerts;
          billingSummaries.value = keepNotes.billingSummaries;
          paymentFailures.value = keepNotes.paymentFailures;
          productUpdates.value = keepNotes.productUpdates;
          billingFrequency.value = keepNotes.billingFrequency;
          isNotificationsDirty.value = true;
        }
        showNotice(
          res.message ?? 'Profile saved successfully.',
          isSuccess: true,
        );
      } else {
        showNotice(
          res.message ?? 'Unable to save profile changes.',
          isSuccess: false,
        );
      }
    } finally {
      isSavingProfile.value = false;
    }
  }

  void discardGeneral() {
    _restoreGeneralFromSnapshot();
    showNotice('Unsaved changes discarded.', isSuccess: false);
  }

  Future<void> savePreferences() async {
    final prefs = UserPreferencesModel(
      language: selectedLanguage.value,
      timezone: selectedTimeZone.value,
      dateFormat: selectedDateFormat.value,
      theme: 'light',
    );

    if (!_hasLiveBackend) {
      isPreferencesDirty.value = false;
      showNotice('Preferences saved.', isSuccess: true);
      return;
    }

    isSavingPreferences.value = true;
    try {
      final res = await _authService.updatePreferences(prefs);
      if (res.success && res.data != null) {
        final base = _savedSnapshot;
        if (base != null) {
          final merged = _copyUser(base, preferences: res.data);
          _savedSnapshot = merged;
          if (Get.isRegistered<GlobalController>()) {
            await GlobalController.to.syncCurrentUser(merged);
          }
        }
        selectedLanguage.value = res.data!.language;
        selectedTimeZone.value = res.data!.timezone;
        selectedDateFormat.value = res.data!.dateFormat;
        selectedTheme.value = 'light';
        isPreferencesDirty.value = false;
        showNotice(res.message ?? 'Preferences saved.', isSuccess: true);
      } else {
        showNotice(
          res.message ?? 'Unable to save preferences.',
          isSuccess: false,
        );
      }
    } finally {
      isSavingPreferences.value = false;
    }
  }

  void discardPreferences() {
    _restorePreferencesFromSnapshot();
    showNotice('Unsaved changes discarded.', isSuccess: false);
  }

  Future<void> saveNotifications() async {
    final notes = UserNotificationsModel(
      securityAlerts: securityAlerts.value,
      billingSummaries: billingSummaries.value,
      paymentFailures: paymentFailures.value,
      productUpdates: productUpdates.value,
      billingFrequency: billingFrequency.value,
    );

    if (!_hasLiveBackend) {
      isNotificationsDirty.value = false;
      showNotice('Notification preferences saved.', isSuccess: true);
      return;
    }

    isSavingNotifications.value = true;
    try {
      final res = await _authService.updateNotificationPreferences(notes);
      if (res.success && res.data != null) {
        final base = _savedSnapshot;
        if (base != null) {
          final merged = _copyUser(base, notifications: res.data);
          _savedSnapshot = merged;
          if (Get.isRegistered<GlobalController>()) {
            await GlobalController.to.syncCurrentUser(merged);
          }
        }
        securityAlerts.value = res.data!.securityAlerts;
        billingSummaries.value = res.data!.billingSummaries;
        paymentFailures.value = res.data!.paymentFailures;
        productUpdates.value = res.data!.productUpdates;
        billingFrequency.value = res.data!.billingFrequency;
        isNotificationsDirty.value = false;
        showNotice(
          res.message ?? 'Notification preferences saved.',
          isSuccess: true,
        );
      } else {
        showNotice(
          res.message ?? 'Unable to save notification preferences.',
          isSuccess: false,
        );
      }
    } finally {
      isSavingNotifications.value = false;
    }
  }

  void discardNotifications() {
    _restoreNotificationsFromSnapshot();
    showNotice('Unsaved changes discarded.', isSuccess: false);
  }

  // Email Verification Handlers
  Future<void> resendEmailVerification() async {
    if (!_hasLiveBackend) {
      showNotice('Verification link sent to ${emailController.text.trim()}.');
      return;
    }
    final res = await _authService.resendEmailVerification();
    if (res.success) {
      final token = res.data?['verification_token']?.toString();
      if (token != null && token.isNotEmpty) {
        emailVerifyTokenController.text = token;
      }
      isVerifyEmailModalOpen.value = true;
      showNotice(res.message ?? 'Verification link sent.', isSuccess: true);
    } else {
      showNotice(res.message ?? 'Failed to send verification.', isSuccess: false);
    }
  }

  void openVerifyEmailModal() {
    emailVerifyError.value = '';
    isVerifyEmailModalOpen.value = true;
  }

  void closeVerifyEmailModal() {
    isVerifyEmailModalOpen.value = false;
  }

  Future<void> confirmEmailVerification() async {
    final token = emailVerifyTokenController.text.trim();
    if (token.isEmpty) {
      emailVerifyError.value = 'Enter the verification token.';
      return;
    }
    final res = await _authService.confirmEmailVerification(token);
    if (res.success && res.data != null) {
      isVerifyEmailModalOpen.value = false;
      emailVerifyTokenController.clear();
      if (Get.isRegistered<GlobalController>()) {
        await GlobalController.to.syncCurrentUser(res.data!);
      }
      _populateFromUser(res.data!);
      showNotice(res.message ?? 'Email verified successfully.', isSuccess: true);
    } else {
      emailVerifyError.value = res.message ?? 'Invalid or expired token.';
    }
  }

  void signOut() {
    if (Get.isRegistered<GlobalController>()) {
      GlobalController.to.logout();
    } else {
      showNotice('Signed out. Subsyra session terminated.', isSuccess: false);
    }
  }

  // ---------------------------------------------------------------------------
  // Security Actions (Password & 2FA)
  // ---------------------------------------------------------------------------
  Future<void> updatePassword() async {
    final cur = currentPasswordController.text;
    final next = newPasswordController.text;
    final conf = confirmPasswordController.text;

    if (cur.isEmpty) {
      passwordError.value = 'Enter your current password.';
      return;
    }
    if (next.length < 8) {
      passwordError.value = 'New password must be at least 8 characters.';
      return;
    }
    if (next == cur) {
      passwordError.value =
          'New password must differ from the current password.';
      return;
    }
    if (next != conf) {
      passwordError.value = 'New password and confirmation do not match.';
      return;
    }

    passwordError.value = '';

    if (!_hasLiveBackend) {
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      showNotice(
        'Password updated successfully. Other devices must sign in again.',
        isSuccess: true,
      );
      return;
    }

    isUpdatingPassword.value = true;
    try {
      final res = await _authService.changePassword(
        currentPassword: cur,
        newPassword: next,
        confirmPassword: conf,
      );
      if (res.success) {
        currentPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();
        await loadSessions();
        showNotice(
          res.message ??
              'Password updated successfully. Other devices must sign in again.',
          isSuccess: true,
        );
      } else {
        passwordError.value =
            res.message ?? 'Failed to update password. Check your current password.';
      }
    } finally {
      isUpdatingPassword.value = false;
    }
  }

  Future<void> toggleTwoFactor(bool value) async {
    if (!_hasLiveBackend) {
      twoFactorEnabled.value = value;
      showNotice(
        value
            ? 'Two-factor authentication enabled.'
            : 'Two-factor authentication disabled.',
        isSuccess: value,
      );
      return;
    }

    twoFactorModalError.value = '';
    if (value) {
      twoFactorCodeController.clear();
      final res = await _authService.setupTwoFactor();
      if (res.success && res.data != null) {
        pendingTwoFactorSecret.value = res.data!['secret']?.toString() ?? '';
        pendingTwoFactorUri.value = res.data!['otpauth_url']?.toString() ?? '';
        isTwoFactorSetupOpen.value = true;
      } else {
        showNotice(res.message ?? 'Could not initialize 2FA setup.', isSuccess: false);
      }
    } else {
      twoFactorDisablePasswordController.clear();
      isTwoFactorDisableOpen.value = true;
    }
  }

  void closeTwoFactorModals() {
    isTwoFactorSetupOpen.value = false;
    isTwoFactorDisableOpen.value = false;
    twoFactorModalError.value = '';
  }

  Future<void> confirmEnableTwoFactor() async {
    final code = twoFactorCodeController.text.trim();
    if (code.length != 6) {
      twoFactorModalError.value = 'Enter the 6-digit code from your authenticator app.';
      return;
    }
    final res = await _authService.enableTwoFactor(
      code: code,
      secret: pendingTwoFactorSecret.value.isNotEmpty
          ? pendingTwoFactorSecret.value
          : null,
    );
    if (res.success) {
      twoFactorEnabled.value = true;
      isTwoFactorSetupOpen.value = false;
      final codes = (res.data?['recovery_codes'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();
      if (codes.isNotEmpty) {
        recoveryCodes.assignAll(codes);
        remainingRecoveryCodes.value = codes.length;
        codesOpen.value = true;
      }
      showNotice(res.message ?? 'Two-factor authentication enabled.', isSuccess: true);
    } else {
      twoFactorModalError.value = res.message ?? 'Invalid authenticator code.';
    }
  }

  Future<void> confirmDisableTwoFactor() async {
    final pwd = twoFactorDisablePasswordController.text;
    if (pwd.isEmpty) {
      twoFactorModalError.value = 'Enter your password to disable 2FA.';
      return;
    }
    final res = await _authService.disableTwoFactor(password: pwd);
    if (res.success) {
      twoFactorEnabled.value = false;
      isTwoFactorDisableOpen.value = false;
      codesOpen.value = false;
      recoveryCodes.clear();
      remainingRecoveryCodes.value = 0;
      showNotice(res.message ?? 'Two-factor authentication disabled.', isSuccess: false);
    } else {
      twoFactorModalError.value = res.message ?? 'Incorrect password.';
    }
  }

  Future<void> toggleRecoveryCodes() async {
    codesOpen.value = !codesOpen.value;
    if (codesOpen.value && _hasLiveBackend && recoveryCodes.isEmpty) {
      await loadRecoveryCodesSummary();
    }
  }

  Future<void> loadRecoveryCodesSummary() async {
    final res = await _authService.getRecoveryCodes();
    if (res.success && res.data != null) {
      remainingRecoveryCodes.value = res.data!['remaining_codes'] as int? ?? 0;
      final hints = (res.data!['codes'] as List<dynamic>? ?? [])
          .where((e) => e is Map && e['is_used'] != true)
          .map((e) => (e as Map)['hint']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
      if (recoveryCodes.isEmpty ||
          recoveryCodes.every((code) => code.contains('****'))) {
        recoveryCodes.assignAll(hints);
      }
    }
  }

  Future<void> regenerateRecoveryCodes() async {
    if (!_hasLiveBackend) {
      recoveryCodes.assignAll(
        List.generate(6, (i) => 'SUB-${4100 + i * 17}-${8200 + i * 23}'),
      );
      codesOpen.value = true;
      showNotice(
        'New recovery codes generated. Previous codes have been invalidated.',
        isSuccess: true,
      );
      return;
    }

    final res = await _authService.regenerateRecoveryCodes();
    if (res.success && res.data != null) {
      final codes = (res.data!['recovery_codes'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();
      recoveryCodes.assignAll(codes);
      remainingRecoveryCodes.value = codes.length;
      codesOpen.value = true;
      showNotice(
        res.message ??
            'New recovery codes generated. Previous codes have been invalidated.',
        isSuccess: true,
      );
    } else {
      showNotice(
        res.message ?? 'Enable 2FA first before regenerating recovery codes.',
        isSuccess: false,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Session Actions
  // ---------------------------------------------------------------------------
  Future<void> loadSessions() async {
    if (!_hasLiveBackend) return;
    isLoadingSessions.value = true;
    try {
      final res = await _authService.getSessions();
      if (res.success && res.data != null) {
        sessions.assignAll(res.data!.map(ProfileSessionModel.fromDto));
      }
    } finally {
      isLoadingSessions.value = false;
    }
  }

  Future<void> logoutSession(int id) async {
    final session = sessions.firstWhereOrNull((s) => s.id == id);
    if (!_hasLiveBackend) {
      if (session != null) {
        sessions.removeWhere((s) => s.id == id);
        showNotice('${session.device} was logged out.', isSuccess: true);
      }
      return;
    }

    final res = await _authService.revokeSession(id);
    if (res.success) {
      sessions.removeWhere((s) => s.id == id);
      showNotice(
        res.message ?? '${session?.device ?? 'Device'} was logged out.',
        isSuccess: true,
      );
    } else {
      showNotice(res.message ?? 'Failed to log out device.', isSuccess: false);
    }
  }

  Future<void> logoutAllOtherSessions() async {
    if (!_hasLiveBackend) {
      sessions.removeWhere((s) => !s.isCurrent);
      showNotice('Logged out of all other sessions.', isSuccess: true);
      return;
    }

    final res = await _authService.revokeOtherSessions();
    if (res.success) {
      sessions.removeWhere((s) => !s.isCurrent);
      showNotice(
        res.message ?? 'Logged out of all other sessions.',
        isSuccess: true,
      );
    } else {
      showNotice(
        res.message ?? 'Failed to log out other sessions.',
        isSuccess: false,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Danger Actions (Data Export & Account Deletion)
  // ---------------------------------------------------------------------------
  Future<void> exportPersonalData() async {
    if (!_hasLiveBackend) {
      showNotice(
        'Preparing your personal data export. We will email a download link.',
        isSuccess: false,
      );
      return;
    }

    isExportingData.value = true;
    try {
      final res = await _authService.exportPersonalData();
      if (res.success && res.data != null) {
        final formatted = const JsonEncoder.withIndent('  ').convert(res.data);
        lastExportedJson.value = formatted;
        await Clipboard.setData(ClipboardData(text: formatted));
        showNotice(
          'Personal data JSON export prepared and copied to clipboard.',
          isSuccess: true,
        );
      } else {
        showNotice(
          res.message ?? 'Failed to export personal data.',
          isSuccess: false,
        );
      }
    } finally {
      isExportingData.value = false;
    }
  }

  void openDeleteAccountModal() {
    deletePasswordController.clear();
    deletePasswordError.value = '';
    isDeleteModalOpen.value = true;
  }

  void closeDeleteAccountModal() {
    isDeleteModalOpen.value = false;
  }

  Future<void> confirmDeleteAccount() async {
    final password = deletePasswordController.text;
    if (password.isEmpty) {
      deletePasswordError.value = 'Enter your password to confirm.';
      return;
    }

    if (!_hasLiveBackend) {
      isDeleteModalOpen.value = false;
      showNotice(
        'Deletion requested. Account scheduled for permanent removal.',
        isSuccess: false,
      );
      return;
    }

    isDeletingAccount.value = true;
    try {
      final res = await _authService.deleteAccount(password: password);
      if (res.success) {
        isDeleteModalOpen.value = false;
        if (Get.isRegistered<GlobalController>()) {
          GlobalController.to.isAuthenticated.value = false;
          GlobalController.to.currentUser.value = null;
        }
        if (Get.key.currentState != null) {
          Get.offAllNamed(Routes.login);
        }
        showNotice(
          res.message ?? 'Account permanently deactivated.',
          isSuccess: false,
        );
      } else {
        deletePasswordError.value =
            res.message ?? 'Incorrect password. Please try again.';
      }
    } finally {
      isDeletingAccount.value = false;
    }
  }
}
