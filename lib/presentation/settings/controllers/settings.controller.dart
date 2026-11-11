import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Representation of an active settings section tab.
enum SettingsTab {
  org(
    'Organization Profile',
    'Company, branding & defaults',
    LucideIcons.building,
  ),
  billing(
    'Billing Engine',
    'Proration, dunning & trials',
    LucideIcons.creditCard,
  ),
  gateways(
    'Payment Gateways',
    'Razorpay, Stripe & routing',
    LucideIcons.wallet,
  ),
  tax('Tax & Invoicing', 'GST, numbering & terms', LucideIcons.fileText),
  notif('Notifications', 'Emails & templates', LucideIcons.bell),
  team('Team & Access', 'Members & permissions', LucideIcons.users),
  dev('Developers', 'API keys & webhooks', LucideIcons.code),
  security('Security', '2FA, sessions & danger zone', LucideIcons.shield);

  const SettingsTab(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}

/// Swatch option for brand accent colors.
class AccentSwatch {
  const AccentSwatch({
    required this.key,
    required this.name,
    required this.color,
  });

  final String key;
  final String name;
  final Color color;
}

/// Team member model for settings.
class TeamMemberItem {
  TeamMemberItem({
    required this.name,
    required this.email,
    required this.role,
    required this.status,
  });

  final String name;
  final String email;
  String role;
  String status;

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
  bool get isActive => status == 'Active';
}

/// API Key item model.
class ApiKeyItem {
  ApiKeyItem({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    required this.scope,
    required this.created,
    required this.lastUsed,
  });

  final int id;
  final String name;
  final String type; // 'Secret' | 'Publishable'
  final String value;
  final String scope;
  final String created;
  final String lastUsed;
}

/// Webhook endpoint model.
class WebhookEndpointItem {
  WebhookEndpointItem({
    required this.url,
    required this.status,
    required this.events,
    required this.summary,
  });

  final String url;
  final String status; // 'Active' | 'Failing'
  final List<String> events;
  final String summary;

  String get eventsText => events.join(', ');
  bool get isActive => status == 'Active';
}

/// Webhook delivery log entry.
class WebhookLogItem {
  const WebhookLogItem({
    required this.event,
    required this.code,
    required this.time,
  });

  final String event;
  final String code;
  final String time;

  bool get isSuccess => code == '200';
}

/// Active user device session.
class DeviceSessionItem {
  const DeviceSessionItem({
    required this.device,
    required this.where,
    required this.last,
    required this.current,
  });

  final String device;
  final String where;
  final String last;
  final bool current;
}

/// Audit log entry model.
class AuditLogItem {
  const AuditLogItem({
    required this.time,
    required this.actor,
    required this.action,
    required this.detail,
  });

  final String time;
  final String actor;
  final String action;
  final String detail;
}

/// Notification banner item.
class SettingsNotice {
  const SettingsNotice({required this.text, required this.isSuccess});

  final String text;
  final bool isSuccess;
}

/// Main business controller for the Settings Screen.
class SettingsController extends GetxController {
  // ---------------------------------------------------------------------------
  // Global View State
  // ---------------------------------------------------------------------------
  final Rx<SettingsTab> activeTab = SettingsTab.org.obs;
  final RxBool hasUnsavedChanges = false.obs;
  final Rxn<SettingsNotice> notice = Rxn<SettingsNotice>();

  // ---------------------------------------------------------------------------
  // 1. Organization Profile
  // ---------------------------------------------------------------------------
  final TextEditingController orgNameController = TextEditingController(
    text: 'Subsyra Technologies',
  );
  final TextEditingController orgLegalController = TextEditingController(
    text: 'Subsyra Technologies Pvt. Ltd.',
  );
  final TextEditingController orgEmailController = TextEditingController(
    text: 'billing@subsyra.example',
  );
  final TextEditingController orgPhoneController = TextEditingController(
    text: '+91 90000 00000',
  );
  final TextEditingController orgWebsiteController = TextEditingController(
    text: 'https://subsyra.example',
  );
  final TextEditingController orgAddressController = TextEditingController(
    text: '4th Floor, Example Tower, Sector 5, Kolkata 700091, India',
  );

  final List<AccentSwatch> swatches = const [
    AccentSwatch(key: 'orange', name: 'Orange', color: AppColors.accentOrange),
    AccentSwatch(key: 'black', name: 'Black', color: AppColors.primaryDark),
    AccentSwatch(key: 'blue', name: 'Blue', color: AppColors.accentBlue),
    AccentSwatch(key: 'green', name: 'Green', color: AppColors.successText),
    AccentSwatch(
      key: 'violet',
      name: 'Violet',
      color: AppColors.accentPurpleText,
    ),
    AccentSwatch(key: 'red', name: 'Red', color: AppColors.dangerText),
  ];

  final RxString selectedAccentKey = 'orange'.obs;
  AccentSwatch get currentAccent =>
      swatches.firstWhere((s) => s.key == selectedAccentKey.value);

  final RxString currency = 'INR'.obs;
  final RxString timezone = 'IST'.obs;
  final RxString dateFormat = 'DD.MM.YYYY'.obs;
  final RxString fiscalYear = 'April'.obs;

  String get currencySymbol => switch (currency.value) {
    'USD' => '\$',
    'EUR' => '€',
    'GBP' => '£',
    _ => '₹',
  };

  String get datePreview => switch (dateFormat.value) {
    'DD/MM/YYYY' => '01/11/2026',
    'YYYY-MM-DD' => '2026-11-01',
    _ => '01.11.2026',
  };

  // ---------------------------------------------------------------------------
  // 2. Billing Engine
  // ---------------------------------------------------------------------------
  final RxString prorationPolicy = 'immediate'.obs; // 'immediate' | 'cycle'
  final RxList<int> dunningDays = <int>[1, 3, 7].obs;
  final RxString gracePeriod = '5'.obs;
  final RxString onFailAction = 'pause'.obs; // 'keep' | 'pause' | 'cancel'
  final RxBool selfCancelEnabled = true.obs;
  final RxBool pauseEnabled = true.obs;
  final RxString pauseCycles = '2'.obs;
  final RxBool cardForTrial = true.obs;
  final RxBool autoConvertTrial = true.obs;

  String get prorationHint => prorationPolicy.value == 'immediate'
      ? 'Upgrades charge the prorated difference right away. Downgrades credit the unused time on the next invoice.'
      : 'Plan changes take effect at the end of the current billing cycle. No proration is charged.';

  String get dunningSummary {
    final sched = dunningDays.isNotEmpty
        ? 'Day ${dunningDays.join(', ')}'
        : 'no retries';
    final actionText = switch (onFailAction.value) {
      'keep' => 'keep the subscription active',
      'cancel' => 'cancel the subscription automatically',
      _ => 'pause access',
    };
    return 'Retries on $sched · ${gracePeriod.value}-day grace period · if every retry fails, $actionText.';
  }

  // ---------------------------------------------------------------------------
  // 3. Payment Gateways
  // ---------------------------------------------------------------------------
  final RxString gatewayMode = 'test'.obs; // 'test' | 'live'
  final TextEditingController rzIdController = TextEditingController(
    text: 'rzp_test_EXAMPLE0001',
  );
  final TextEditingController rzSecretController = TextEditingController(
    text: 'EXAMPLE_SECRET_0001',
  );
  final TextEditingController rzHookController = TextEditingController(
    text: 'EXAMPLE_WEBHOOK_0001',
  );
  final RxBool rzRevealSecret = false.obs;
  final RxBool rzAutoCapture = true.obs;
  final RxBool rzUpiAutopay = true.obs;

  final TextEditingController stPubController = TextEditingController(
    text: 'pk_test_EXAMPLE0001',
  );
  final TextEditingController stSecretController = TextEditingController(
    text: 'sk_test_EXAMPLE0001',
  );
  final TextEditingController stHookController = TextEditingController(
    text: 'whsec_EXAMPLE0001',
  );
  final RxBool stRevealSecret = false.obs;
  final RxBool stApplePay = false.obs;
  final RxBool stGooglePay = true.obs;

  final RxBool manualBankTransferEnabled = true.obs;
  final TextEditingController
  manualInstructionsController = TextEditingController(
    text:
        'Pay by NEFT / RTGS to the account below and email the UTR to billing@subsyra.example. Payments are reconciled within one business day.',
  );

  final RxString primaryGateway = 'razorpay'.obs;
  final RxString fallbackGateway = 'stripe'.obs;

  String get routingHint => fallbackGateway.value == 'none'
      ? 'If ${primaryGateway.value} is down, payments fail and enter the dunning schedule.'
      : 'If ${primaryGateway.value} fails or is down, new payment attempts route to ${fallbackGateway.value}.';

  // ---------------------------------------------------------------------------
  // 4. Tax & Invoicing
  // ---------------------------------------------------------------------------
  final TextEditingController gstinController = TextEditingController(
    text: '29ABCDE1234F1Z5',
  );
  final TextEditingController panController = TextEditingController(
    text: 'ABCDE1234F',
  );
  final RxString gstRate = '18igst'.obs;
  final RxBool rcmEnabled = false.obs;

  final RxString invoicePrefix = 'INV-2026-'.obs;
  final RxString invoiceStartNumber = '1'.obs;

  final TextEditingController invPrefixController = TextEditingController(
    text: 'INV-2026-',
  );
  final TextEditingController invStartNumberController = TextEditingController(
    text: '1',
  );

  final RxString paymentTerms = '15'.obs;
  final TextEditingController invoiceNotesController = TextEditingController(
    text: 'Thank you for your business. Payment is due by the date shown.',
  );
  final TextEditingController invoiceBankDetailsController =
      TextEditingController(
        text: 'Example Bank · A/C 0000000000 · IFSC EXMP0000001',
      );
  final RxBool autoInvoiceEnabled = true.obs;

  String get nextInvoiceNumber {
    final prefix = invoicePrefix.value;
    final numStr = invoiceStartNumber.value.trim();
    final padded = (numStr.isEmpty ? '1' : numStr).padLeft(4, '0');
    return '$prefix$padded';
  }

  // ---------------------------------------------------------------------------
  // 5. Notifications
  // ---------------------------------------------------------------------------
  final RxBool notifyRenewal = true.obs;
  final RxBool notifyPaymentSuccess = true.obs;
  final RxBool notifyPaymentFailed = true.obs;
  final RxBool notifySubChange = true.obs;
  final RxBool notifyRefund = true.obs;

  final RxString emailProvider = 'smtp'.obs;
  final TextEditingController fromNameController = TextEditingController(
    text: 'Subsyra Billing',
  );
  final TextEditingController fromEmailController = TextEditingController(
    text: 'billing@subsyra.example',
  );

  final RxString selectedTemplateKey = 'renewal'.obs;

  Map<String, List<String>> get emailTemplates => {
    'renewal': [
      'Renewal reminder',
      'Your Growth Plan renews in 3 days',
      'Hi [customer_name],\n\nYour Growth Plan renews on [renewal_date]. We will charge ₹1,768.82 to your saved payment method.\n\nNo action is needed.',
    ],
    'success': [
      'Payment successful',
      'Payment received · invoice [invoice_number]',
      'Hi [customer_name],\n\nThanks! We received ₹1,768.82 for your Growth Plan.\nYour invoice is attached as a PDF.',
    ],
    'failed': [
      'Payment failed',
      'Action needed: your payment did not go through',
      'Hi [customer_name],\n\nWe could not charge ₹1,768.82. Reason: [failure_reason].\nPlease update your payment method before [grace_end_date] to keep access.',
    ],
    'sub': [
      'Subscription change',
      'Your subscription was updated',
      'Hi [customer_name],\n\nYour subscription is now [new_status] on the [plan_name] plan.\nChanges apply from [effective_date].',
    ],
    'refund': [
      'Refund processed',
      'Your refund of ₹500.00 is on its way',
      'Hi [customer_name],\n\nWe have refunded ₹500.00 to your original payment method.\nIt can take 5–7 business days to appear.',
    ],
  };

  // ---------------------------------------------------------------------------
  // 6. Team & Access (RBAC)
  // ---------------------------------------------------------------------------
  final RxList<TeamMemberItem> teamMembers = <TeamMemberItem>[
    TeamMemberItem(
      name: 'Saurav Kumar',
      email: 'saurav@subsyra.example',
      role: 'Owner',
      status: 'Active',
    ),
    TeamMemberItem(
      name: 'Riya Sen',
      email: 'riya@subsyra.example',
      role: 'Admin',
      status: 'Active',
    ),
    TeamMemberItem(
      name: 'Dev Malhotra',
      email: 'dev@subsyra.example',
      role: 'Billing Manager',
      status: 'Active',
    ),
    TeamMemberItem(
      name: 'Tara Iyer',
      email: 'tara@subsyra.example',
      role: 'Support / Read-only',
      status: 'Active',
    ),
    TeamMemberItem(
      name: 'Nikhil Rao',
      email: 'nikhil@subsyra.example',
      role: 'Billing Manager',
      status: 'Pending',
    ),
  ].obs;

  final List<String> roleOptions = const [
    'Admin',
    'Billing Manager',
    'Support / Read-only',
  ];

  final List<String> permissionLabels = const [
    'Issue refunds',
    'Manage plans',
    'View revenue analytics',
    'Export customer CSV',
    'Manage team',
    'Manage API keys',
  ];

  // Matrix: [PermissionIndex][RoleIndex] where RoleIndex: 0=Owner, 1=Admin, 2=BillingMgr, 3=Support
  final RxList<List<bool>> permissionsMatrix = <List<bool>>[
    [true, true, true, false],
    [true, true, false, false],
    [true, true, true, false],
    [true, true, false, false],
    [true, true, false, false],
    [true, true, false, false],
  ].obs;

  // Invite modal state
  final RxBool isInviteModalOpen = false.obs;
  final TextEditingController inviteEmailController = TextEditingController();
  final RxString inviteSelectedRole = 'Admin'.obs;
  final RxString inviteError = ''.obs;

  // ---------------------------------------------------------------------------
  // 7. Developer & Webhooks
  // ---------------------------------------------------------------------------
  final RxList<ApiKeyItem> apiKeys = <ApiKeyItem>[
    ApiKeyItem(
      id: 1,
      name: 'Production backend',
      type: 'Secret',
      value: 'sk_live_EXAMPLE_k9Q2',
      scope: 'Full access',
      created: '12.08.2026',
      lastUsed: '2 hours ago',
    ),
    ApiKeyItem(
      id: 2,
      name: 'Checkout (web)',
      type: 'Publishable',
      value: 'pk_live_EXAMPLE_m4Z8',
      scope: 'Checkout only',
      created: '12.08.2026',
      lastUsed: 'Today',
    ),
    ApiKeyItem(
      id: 3,
      name: 'Reporting script',
      type: 'Secret',
      value: 'sk_live_EXAMPLE_r7T1',
      scope: 'Read-only',
      created: '03.10.2026',
      lastUsed: '9 days ago',
    ),
  ].obs;

  final RxMap<int, bool> revealedApiKeys = <int, bool>{}.obs;

  // Create Key Modal state
  final RxBool isCreateKeyModalOpen = false.obs;
  final TextEditingController newKeyNameController = TextEditingController();
  final RxString newKeyType = 'Secret'.obs;
  final RxString newKeyScope = 'Full access'.obs;
  final RxString keyModalError = ''.obs;
  int _keySeq = 4;

  final RxList<WebhookEndpointItem> webhookEndpoints = <WebhookEndpointItem>[
    WebhookEndpointItem(
      url: 'https://api.northwind.example/hooks/subsyra',
      status: 'Active',
      events: [
        'subscription.created',
        'payment.failed',
        'invoice.paid',
        'refund.processed',
      ],
      summary: 'Last delivery 2 minutes ago · 200 OK',
    ),
    WebhookEndpointItem(
      url: 'https://billing.acme-studio.example/webhook',
      status: 'Failing',
      events: ['payment.failed', 'refund.processed'],
      summary: 'Last 3 deliveries failed · retrying',
    ),
    WebhookEndpointItem(
      url: 'https://hooks.example.dev/subsyra-test',
      status: 'Active',
      events: [
        'subscription.created',
        'subscription.cancelled',
        'invoice.paid',
      ],
      summary: 'Last delivery yesterday · 200 OK',
    ),
  ].obs;

  // Webhook Delivery Logs Drawer
  final RxnInt selectedEndpointLogIndex = RxnInt();
  final RxInt selectedLogItemIndex = 0.obs;

  final List<List<WebhookLogItem>> endpointLogs = const [
    [
      WebhookLogItem(event: 'invoice.paid', code: '200', time: '2 minutes ago'),
      WebhookLogItem(
        event: 'subscription.created',
        code: '200',
        time: '1 hour ago',
      ),
      WebhookLogItem(event: 'payment.failed', code: '200', time: 'Yesterday'),
      WebhookLogItem(
        event: 'refund.processed',
        code: '200',
        time: '3 days ago',
      ),
    ],
    [
      WebhookLogItem(
        event: 'payment.failed',
        code: '500',
        time: '12 minutes ago',
      ),
      WebhookLogItem(event: 'payment.failed', code: '500', time: '1 hour ago'),
      WebhookLogItem(
        event: 'refund.processed',
        code: '504',
        time: '5 hours ago',
      ),
      WebhookLogItem(
        event: 'refund.processed',
        code: '200',
        time: '4 days ago',
      ),
    ],
    [
      WebhookLogItem(event: 'invoice.paid', code: '200', time: 'Yesterday'),
      WebhookLogItem(
        event: 'subscription.cancelled',
        code: '200',
        time: '2 days ago',
      ),
      WebhookLogItem(
        event: 'subscription.created',
        code: '200',
        time: '5 days ago',
      ),
    ],
  ];

  // ---------------------------------------------------------------------------
  // 8. Security & Sessions
  // ---------------------------------------------------------------------------
  final RxBool enforce2fa = true.obs;

  final RxList<DeviceSessionItem> deviceSessions = <DeviceSessionItem>[
    const DeviceSessionItem(
      device: 'Chrome on Windows',
      where: 'Kolkata, IN',
      last: 'Active now',
      current: true,
    ),
    const DeviceSessionItem(
      device: 'Safari on iPhone',
      where: 'Mumbai, IN',
      last: '2 hours ago',
      current: false,
    ),
    const DeviceSessionItem(
      device: 'Firefox on macOS',
      where: 'Delhi, IN',
      last: 'Yesterday',
      current: false,
    ),
    const DeviceSessionItem(
      device: 'Edge on Windows',
      where: 'Pune, IN',
      last: '4 days ago',
      current: false,
    ),
  ].obs;

  final List<AuditLogItem> auditLogs = const [
    AuditLogItem(
      time: '01.11.2026 10:12',
      actor: 'Saurav Kumar',
      action: 'Refund issued',
      detail: '₹500.00 on pay_Nhg2tWs6Kd',
    ),
    AuditLogItem(
      time: '31.10.2026 18:40',
      actor: 'Riya Sen',
      action: 'Plan price changed',
      detail: 'Growth ₹1,299 → ₹1,499',
    ),
    AuditLogItem(
      time: '30.10.2026 09:05',
      actor: 'Saurav Kumar',
      action: 'API key rotated',
      detail: 'Production backend',
    ),
    AuditLogItem(
      time: '28.10.2026 15:22',
      actor: 'Dev Malhotra',
      action: 'Invoice voided',
      detail: 'INV-20261015-1036',
    ),
    AuditLogItem(
      time: '25.10.2026 11:08',
      actor: 'Saurav Kumar',
      action: 'Team member invited',
      detail: 'nikhil@subsyra.example',
    ),
  ];

  // Danger zone confirm modal
  final RxnString dangerModalAction = RxnString(); // 'transfer' | 'close'
  final RxString transferTarget = 'Riya Sen'.obs;
  final TextEditingController dangerConfirmInputController =
      TextEditingController();
  final RxString dangerConfirmError = ''.obs;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------
  @override
  void onInit() {
    super.onInit();
    // Track modifications to mark dirty state
    final textControllers = [
      orgNameController,
      orgLegalController,
      orgEmailController,
      orgPhoneController,
      orgWebsiteController,
      orgAddressController,
      rzIdController,
      rzSecretController,
      rzHookController,
      stPubController,
      stSecretController,
      stHookController,
      manualInstructionsController,
      gstinController,
      panController,
      invPrefixController,
      invStartNumberController,
      invoiceNotesController,
      invoiceBankDetailsController,
      fromNameController,
      fromEmailController,
    ];
    for (final c in textControllers) {
      c.addListener(() => hasUnsavedChanges.value = true);
    }
    invPrefixController.addListener(() {
      invoicePrefix.value = invPrefixController.text;
    });
    invStartNumberController.addListener(() {
      invoiceStartNumber.value = invStartNumberController.text;
    });
  }

  @override
  void onClose() {
    final controllers = [
      orgNameController,
      orgLegalController,
      orgEmailController,
      orgPhoneController,
      orgWebsiteController,
      orgAddressController,
      rzIdController,
      rzSecretController,
      rzHookController,
      stPubController,
      stSecretController,
      stHookController,
      manualInstructionsController,
      gstinController,
      panController,
      invPrefixController,
      invStartNumberController,
      invoiceNotesController,
      invoiceBankDetailsController,
      fromNameController,
      fromEmailController,
      inviteEmailController,
      newKeyNameController,
      dangerConfirmInputController,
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
  void onTab(SettingsTab tab) {
    activeTab.value = tab;
  }

  void saveAllChanges() {
    hasUnsavedChanges.value = false;
    showNotice('Settings saved successfully.', isSuccess: true);
  }

  void showNotice(String text, {required bool isSuccess}) {
    notice.value = SettingsNotice(text: text, isSuccess: isSuccess);
    if (isSuccess) {
      CustomSnackbar.showSuccess(message: text);
    } else {
      CustomSnackbar.showInfo(message: text);
    }
  }

  void dismissNotice() {
    notice.value = null;
  }

  void markDirty() {
    hasUnsavedChanges.value = true;
  }

  // --- Org Actions ---
  void setAccent(String key) {
    selectedAccentKey.value = key;
    markDirty();
  }

  void setCurrency(String val) {
    currency.value = val;
    markDirty();
  }

  void setTimezone(String val) {
    timezone.value = val;
    markDirty();
  }

  void setDateFormat(String val) {
    dateFormat.value = val;
    markDirty();
  }

  void setFiscalYear(String val) {
    fiscalYear.value = val;
    markDirty();
  }

  void triggerUpload(String label) {
    showNotice('Select a file to upload $label.', isSuccess: false);
  }

  // --- Billing Actions ---
  void setProration(String val) {
    prorationPolicy.value = val;
    markDirty();
  }

  void toggleDunningDay(int day) {
    if (dunningDays.contains(day)) {
      dunningDays.remove(day);
    } else {
      dunningDays.add(day);
      dunningDays.sort();
    }
    markDirty();
  }

  void setGrace(String val) {
    gracePeriod.value = val;
    markDirty();
  }

  void setOnFail(String val) {
    onFailAction.value = val;
    markDirty();
  }

  void setPauseCycles(String val) {
    pauseCycles.value = val;
    markDirty();
  }

  // --- Gateways Actions ---
  void setGatewayMode(String val) {
    gatewayMode.value = val;
    markDirty();
  }

  void toggleRzSecret() {
    rzRevealSecret.toggle();
  }

  void toggleStSecret() {
    stRevealSecret.toggle();
  }

  void setPrimaryGateway(String val) {
    primaryGateway.value = val;
    markDirty();
  }

  void setFallbackGateway(String val) {
    fallbackGateway.value = val;
    markDirty();
  }

  // --- Tax Actions ---
  void setGstRate(String val) {
    gstRate.value = val;
    markDirty();
  }

  void setPaymentTerms(String val) {
    paymentTerms.value = val;
    markDirty();
  }

  // --- Notification Actions ---
  void setEmailProvider(String val) {
    emailProvider.value = val;
    markDirty();
  }

  void selectTemplate(String key) {
    selectedTemplateKey.value = key;
  }

  void sendTestEmail() {
    showNotice(
      'Test email sent to ${fromEmailController.text.trim()}.',
      isSuccess: true,
    );
  }

  // --- Team Actions ---
  void openInviteModal() {
    inviteEmailController.clear();
    inviteSelectedRole.value = 'Admin';
    inviteError.value = '';
    isInviteModalOpen.value = true;
  }

  void closeInviteModal() {
    isInviteModalOpen.value = false;
  }

  void sendTeamInvite() {
    final email = inviteEmailController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      inviteError.value = 'Enter a valid email address.';
      return;
    }
    if (teamMembers.any((m) => m.email.toLowerCase() == email.toLowerCase())) {
      inviteError.value = 'This person is already on the team.';
      return;
    }

    final name = email
        .split('@')
        .first
        .replaceAll(RegExp(r'[._]'), ' ')
        .split(' ')
        .map((s) => s.isNotEmpty ? s[0].toUpperCase() + s.substring(1) : '')
        .join(' ');

    teamMembers.add(
      TeamMemberItem(
        name: name,
        email: email,
        role: inviteSelectedRole.value,
        status: 'Pending',
      ),
    );
    isInviteModalOpen.value = false;
    showNotice(
      'Invite sent to $email as ${inviteSelectedRole.value}.',
      isSuccess: true,
    );
  }

  void removeMember(TeamMemberItem member) {
    if (member.role == 'Owner') return;
    teamMembers.remove(member);
    showNotice('${member.name} was removed from the team.', isSuccess: false);
  }

  void resendInvite(TeamMemberItem member) {
    showNotice('Invite re-sent to ${member.email}.', isSuccess: true);
  }

  void togglePermission(int permIndex, int roleIndex) {
    if (roleIndex == 0) return; // Owner permissions are fixed
    final updated = List<List<bool>>.from(
      permissionsMatrix.map((row) => List<bool>.from(row)),
    );
    updated[permIndex][roleIndex] = !updated[permIndex][roleIndex];
    permissionsMatrix.value = updated;
    markDirty();
  }

  // --- Dev Actions ---
  void openCreateKeyModal() {
    newKeyNameController.clear();
    newKeyType.value = 'Secret';
    newKeyScope.value = 'Full access';
    keyModalError.value = '';
    isCreateKeyModalOpen.value = true;
  }

  void closeCreateKeyModal() {
    isCreateKeyModalOpen.value = false;
  }

  void createApiKey() {
    final name = newKeyNameController.text.trim();
    if (name.isEmpty) {
      keyModalError.value = 'Give the key a name.';
      return;
    }

    final id = _keySeq++;
    final prefix = newKeyType.value == 'Secret'
        ? 'sk_live_EXAMPLE_'
        : 'pk_live_EXAMPLE_';
    final keyVal = '${prefix}n${id}X$id';

    apiKeys.add(
      ApiKeyItem(
        id: id,
        name: name,
        type: newKeyType.value,
        value: keyVal,
        scope: newKeyScope.value,
        created: '01.11.2026',
        lastUsed: 'Never',
      ),
    );

    revealedApiKeys[id] = true;
    isCreateKeyModalOpen.value = false;
    showNotice(
      'Key created. Copy it now, it is only shown in full once.',
      isSuccess: true,
    );
  }

  void toggleKeyVisibility(int id) {
    final current = revealedApiKeys[id] ?? false;
    revealedApiKeys[id] = !current;
  }

  String getDisplayKey(ApiKeyItem item) {
    final isRevealed = revealedApiKeys[item.id] ?? false;
    if (isRevealed) return item.value;
    final length = item.value.length;
    final suffix = length >= 4 ? item.value.substring(length - 4) : item.value;
    return '••••••••••••••••$suffix';
  }

  void revokeApiKey(ApiKeyItem item) {
    apiKeys.remove(item);
    showNotice(
      'Key “${item.name}” was revoked. Requests using it will now fail.',
      isSuccess: true,
    );
  }

  void openLogsDrawer(int endpointIndex) {
    selectedEndpointLogIndex.value = endpointIndex;
    selectedLogItemIndex.value = 0;
  }

  void closeLogsDrawer() {
    selectedEndpointLogIndex.value = null;
  }

  String get currentLogPayload {
    final epIdx = selectedEndpointLogIndex.value;
    if (epIdx == null || epIdx >= endpointLogs.length) return '';
    final logs = endpointLogs[epIdx];
    final itemIdx = selectedLogItemIndex.value;
    if (itemIdx >= logs.length) return '';
    final item = logs[itemIdx];

    return const JsonEncoder.withIndent('  ').convert({
      'id': 'evt_EXAMPLE_${1000 + itemIdx}',
      'type': item.event,
      'created': '2026-11-01T09:4$itemIdx:00Z',
      'data': {
        'object': {'id': 'pay_EXAMPLE', 'amount': 176882, 'currency': 'INR'},
      },
    });
  }

  String get currentLogResponse {
    final epIdx = selectedEndpointLogIndex.value;
    if (epIdx == null || epIdx >= endpointLogs.length) return '';
    final logs = endpointLogs[epIdx];
    final itemIdx = selectedLogItemIndex.value;
    if (itemIdx >= logs.length) return '';
    final code = logs[itemIdx].code;

    return switch (code) {
      '200' => '200 OK · {"received": true}',
      '504' => '504 Gateway Timeout',
      _ => '500 Internal Server Error',
    };
  }

  // --- Security & Danger Zone ---
  void logoutOtherSessions() {
    deviceSessions.removeWhere((s) => !s.current);
    showNotice('Logged out all other sessions.', isSuccess: false);
  }

  void downloadAuditCsv() {
    showNotice('Downloading the audit log as CSV.', isSuccess: false);
  }

  void exportOrganizationData() {
    showNotice(
      'Preparing a full JSON and CSV backup of your organization.',
      isSuccess: false,
    );
  }

  void openDangerModal(String action) {
    dangerModalAction.value = action;
    dangerConfirmInputController.clear();
    dangerConfirmError.value = '';
    transferTarget.value = 'Riya Sen';
  }

  void closeDangerModal() {
    dangerModalAction.value = null;
  }

  void confirmDangerAction() {
    final action = dangerModalAction.value;
    if (action == 'close') {
      if (dangerConfirmInputController.text.trim() != 'CLOSE') {
        dangerConfirmError.value = 'Type CLOSE exactly to continue.';
        return;
      }
      dangerModalAction.value = null;
      showNotice(
        'Account closure requested. This is a prototype, nothing was closed.',
        isSuccess: false,
      );
    } else {
      dangerModalAction.value = null;
      showNotice(
        'Ownership transfer to ${transferTarget.value} requested. They must accept by email.',
        isSuccess: true,
      );
    }
  }
}
