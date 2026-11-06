import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Active device session model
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
}

/// Controller managing all user profile states, preferences, credentials, and actions.
class ProfileController extends GetxController {
  // Navigation tabs
  final RxString selectedTab = 'general'.obs;

  // Unsaved changes flag
  final RxBool isDirty = false.obs;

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
  Worker? _userWorker;

  bool get emailChanged => isEmailChanged.value;

  // ---------------------------------------------------------------------------
  // Avatar State
  // ---------------------------------------------------------------------------
  final RxBool hasCustomPhoto = false.obs;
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

  final RxBool twoFactorEnabled = true.obs;
  final RxBool codesOpen = false.obs;
  final RxInt codeSequence = 1.obs;

  List<String> get recoveryCodes {
    final seq = codeSequence.value;
    return List.generate(6, (i) {
      final part1 = 4821 + seq * 37 + i * 113;
      final part2 = 7310 + seq * 59 + i * 71;
      return 'EXAMPLE-$part1-$part2';
    });
  }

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
  final RxString selectedTheme = 'system'.obs;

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
  final RxList<ProfileSessionModel> sessions = <ProfileSessionModel>[
    const ProfileSessionModel(
      id: 1,
      device: 'Chrome on Windows',
      location: '103.21.0.14 · Kolkata, IN',
      lastActive: 'Active now',
      isCurrent: true,
    ),
    const ProfileSessionModel(
      id: 2,
      device: 'Subsyra Mobile on iOS',
      location: '49.36.8.201 · Mumbai, IN',
      lastActive: '2 hours ago',
      isCurrent: false,
    ),
    const ProfileSessionModel(
      id: 3,
      device: 'Safari on macOS',
      location: '117.200.4.77 · Delhi, IN',
      lastActive: 'Yesterday',
      isCurrent: false,
    ),
    const ProfileSessionModel(
      id: 4,
      device: 'Firefox on Linux',
      location: '122.172.9.33 · Pune, IN',
      lastActive: '4 days ago',
      isCurrent: false,
    ),
  ].obs;

  // ---------------------------------------------------------------------------
  // Danger Zone & Account Deletion State
  // ---------------------------------------------------------------------------
  final RxBool isDeleteModalOpen = false.obs;
  late final TextEditingController deletePasswordController;
  final RxString deletePasswordError = ''.obs;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------
  @override
  void onInit() {
    super.onInit();

    final user = Get.isRegistered<GlobalController>()
        ? GlobalController.to.currentUser.value
        : null;

    final initialEmail = user?.emailAddress ?? savedEmail;
    savedEmail = initialEmail;

    final nameParts = (user?.fullName ?? 'Saurav Kumar').trim().split(RegExp(r'\s+'));
    final first = nameParts.isNotEmpty ? nameParts.first : '';
    final last = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    firstNameController = TextEditingController(text: first);
    lastNameController = TextEditingController(text: last);
    displayNameController = TextEditingController(text: user?.fullName ?? 'Saurav K.');
    jobTitleController = TextEditingController(
      text: user?.isAdmin == true ? 'Platform Admin' : 'Subscriber',
    );
    emailController = TextEditingController(text: initialEmail);
    phoneController = TextEditingController(text: user?.mobileNumber ?? '90000 00000');

    currentPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    deletePasswordController = TextEditingController();

    // Listen to input changes to trigger dirty state
    firstNameController.addListener(_markDirty);
    lastNameController.addListener(_markDirty);
    displayNameController.addListener(_markDirty);
    jobTitleController.addListener(_markDirty);
    emailController.addListener(_onEmailChanged);
    phoneController.addListener(_markDirty);

    if (Get.isRegistered<GlobalController>()) {
      _userWorker = ever<UserModel?>(GlobalController.to.currentUser, (updatedUser) {
        if (updatedUser != null && !isDirty.value) {
          _populateFromUser(updatedUser);
        }
      });

      if (GlobalController.to.currentUser.value == null) {
        GlobalController.to.fetchProfileDetails(silent: true);
      }
    }
  }

  void _onEmailChanged() {
    isEmailChanged.value = emailController.text.trim() != savedEmail;
    _markDirty();
  }

  void _populateFromUser(UserModel user) {
    savedEmail = user.emailAddress;
    final nameParts = user.fullName.trim().split(RegExp(r'\s+'));
    final first = nameParts.isNotEmpty ? nameParts.first : '';
    final last = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    firstNameController.text = first;
    lastNameController.text = last;
    displayNameController.text = user.fullName;
    jobTitleController.text = user.isAdmin ? 'Platform Admin' : 'Subscriber';
    emailController.text = user.emailAddress;
    phoneController.text = user.mobileNumber;
    isDirty.value = false;
  }

  void _markDirty() {
    isDirty.value = true;
  }

  @override
  void onClose() {
    _userWorker?.dispose();
    firstNameController.removeListener(_markDirty);
    lastNameController.removeListener(_markDirty);
    displayNameController.removeListener(_markDirty);
    jobTitleController.removeListener(_markDirty);
    emailController.removeListener(_onEmailChanged);
    phoneController.removeListener(_markDirty);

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
  }

  void showNotice(String message, {bool isSuccess = true}) {
    noticeMessage.value = message;
    isNoticeSuccess.value = isSuccess;
  }

  void dismissNotice() {
    noticeMessage.value = null;
  }

  void changeAvatar() {
    hasCustomPhoto.value = true;
    avatarToneIndex.value = avatarToneIndex.value + 1;
    isDirty.value = true;
    showNotice('Avatar tone updated.', isSuccess: true);
  }

  void removeAvatar() {
    hasCustomPhoto.value = false;
    avatarToneIndex.value = 0;
    isDirty.value = true;
    showNotice('Custom avatar removed.', isSuccess: true);
  }

  void saveAllChanges() {
    if (emailChanged) {
      isDirty.value = false;
      isEmailVerified.value = false;
      showNotice(
        'Profile saved. Verification link sent to ${emailController.text.trim()}.',
        isSuccess: true,
      );
      return;
    }
    isDirty.value = false;
    showNotice('Profile saved successfully.', isSuccess: true);
  }

  void discardAllChanges() {
    firstNameController.text = 'Saurav';
    lastNameController.text = 'Kumar';
    displayNameController.text = 'Saurav K.';
    jobTitleController.text = 'Head of Finance';
    emailController.text = savedEmail;
    phoneController.text = '90000 00000';
    countryCode.value = '+91';
    isEmailVerified.value = true;
    isEmailChanged.value = false;
    hasCustomPhoto.value = false;
    avatarToneIndex.value = 0;
    isDirty.value = false;
    showNotice('Unsaved changes discarded.', isSuccess: false);
  }

  void signOut() {
    if (Get.isRegistered<GlobalController>()) {
      GlobalController.to.logout();
    } else {
      showNotice('Signed out. Subsyra session terminated.', isSuccess: false);
    }
  }

  // Security actions
  void updatePassword() {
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
    currentPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
    showNotice(
      'Password updated successfully. Other devices must sign in again.',
      isSuccess: true,
    );
  }

  void toggleTwoFactor(bool value) {
    twoFactorEnabled.value = value;
    isDirty.value = true;
    showNotice(
      value
          ? 'Two-factor authentication enabled.'
          : 'Two-factor authentication disabled.',
      isSuccess: value,
    );
  }

  void toggleRecoveryCodes() {
    codesOpen.value = !codesOpen.value;
  }

  void regenerateRecoveryCodes() {
    codeSequence.value = codeSequence.value + 1;
    codesOpen.value = true;
    showNotice(
      'New recovery codes generated. Previous codes have been invalidated.',
      isSuccess: true,
    );
  }

  // Session actions
  void logoutSession(int id) {
    final session = sessions.firstWhereOrNull((s) => s.id == id);
    if (session != null) {
      sessions.removeWhere((s) => s.id == id);
      showNotice('${session.device} was logged out.', isSuccess: true);
    }
  }

  void logoutAllOtherSessions() {
    sessions.removeWhere((s) => !s.isCurrent);
    showNotice('Logged out of all other sessions.', isSuccess: true);
  }

  // Danger actions
  void exportPersonalData() {
    showNotice(
      'Preparing your personal data export. We will email a download link.',
      isSuccess: false,
    );
  }

  void openDeleteAccountModal() {
    deletePasswordController.clear();
    deletePasswordError.value = '';
    isDeleteModalOpen.value = true;
  }

  void closeDeleteAccountModal() {
    isDeleteModalOpen.value = false;
  }

  void confirmDeleteAccount() {
    if (deletePasswordController.text.isEmpty) {
      deletePasswordError.value = 'Enter your password to confirm.';
      return;
    }
    isDeleteModalOpen.value = false;
    showNotice(
      'Deletion requested. Account scheduled for permanent removal.',
      isSuccess: false,
    );
  }
}
