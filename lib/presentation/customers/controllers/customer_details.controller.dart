import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/customers/controllers/customers.controller.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Form model representing the customer's account profile.
class CustomerDetailsForm {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String address;
  final String role;
  final String customerSince;
  final String totalSpent;
  final String status;
  final bool hasAvatarPicture;

  const CustomerDetailsForm({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.address,
    required this.role,
    required this.customerSince,
    required this.totalSpent,
    required this.status,
    this.hasAvatarPicture = true,
  });

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  CustomerDetailsForm copyWith({
    String? id,
    String? name,
    String? email,
    String? mobile,
    String? address,
    String? role,
    String? customerSince,
    String? totalSpent,
    String? status,
    bool? hasAvatarPicture,
  }) {
    return CustomerDetailsForm(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      address: address ?? this.address,
      role: role ?? this.role,
      customerSince: customerSince ?? this.customerSince,
      totalSpent: totalSpent ?? this.totalSpent,
      status: status ?? this.status,
      hasAvatarPicture: hasAvatarPicture ?? this.hasAvatarPicture,
    );
  }
}

/// Model representing a subscription history entry.
class CustomerSubscriptionHistoryItem {
  final String plan;
  final String id;
  final String billing;
  final String period;
  final String status;
  final Color backgroundColor;
  final Color foregroundColor;

  const CustomerSubscriptionHistoryItem({
    required this.plan,
    required this.id,
    required this.billing,
    required this.period,
    required this.status,
    required this.backgroundColor,
    required this.foregroundColor,
  });
}

/// Model representing an invoice line item.
class CustomerInvoiceItem {
  final String number;
  final String issued;
  final String due;
  final double subtotalAmount;
  final String status;
  final String paidLabel;
  final String period;

  const CustomerInvoiceItem({
    required this.number,
    required this.issued,
    required this.due,
    required this.subtotalAmount,
    required this.status,
    required this.paidLabel,
    required this.period,
  });

  double get taxAmount => subtotalAmount * 0.18;
  double get totalAmount => subtotalAmount * 1.18;

  String get subtotalFormatted => '₹${subtotalAmount.toStringAsFixed(2)}';
  String get taxFormatted => '₹${taxAmount.toStringAsFixed(2)}';
  String get totalFormatted => '₹${totalAmount.toStringAsFixed(2)}';

  Color get statusBackgroundColor {
    switch (status) {
      case 'PAID':
        return AppColors.successContainer;
      case 'OPEN':
        return AppColors.warningContainer;
      case 'UNCOLLECTIBLE':
        return AppColors.dangerContainer;
      case 'VOID':
        return AppColors.primaryDark;
      case 'DRAFT':
      default:
        return AppColors.lightSurface;
    }
  }

  Color get statusForegroundColor {
    switch (status) {
      case 'PAID':
        return AppColors.successText;
      case 'OPEN':
        return AppColors.accentOrange;
      case 'UNCOLLECTIBLE':
        return AppColors.danger;
      case 'VOID':
        return AppColors.lightSurface;
      case 'DRAFT':
      default:
        return AppColors.textSecondaryLight;
    }
  }

  BorderSide? get statusBorder {
    if (status == 'DRAFT') {
      return const BorderSide(color: AppColors.lightBorder);
    }
    return null;
  }
}

/// Model representing a payment transaction record.
class CustomerPaymentItem {
  final String orderId;
  final String paymentId;
  final double amount;
  final String method;
  final String status;
  final double refundedAmount;
  final String date;

  const CustomerPaymentItem({
    required this.orderId,
    required this.paymentId,
    required this.amount,
    required this.method,
    required this.status,
    required this.refundedAmount,
    required this.date,
  });

  bool get canRefund => status == 'SUCCESS' && refundedAmount < amount;
  double get remainingRefundable => amount - refundedAmount;

  String get amountFormatted => '₹${amount.toStringAsFixed(2)}';
  String get refundedFormatted => '₹${refundedAmount.toStringAsFixed(2)}';

  Color get statusBackgroundColor {
    switch (status) {
      case 'SUCCESS':
        return AppColors.successContainer;
      case 'FAILED':
        return AppColors.dangerContainer;
      case 'REFUNDED':
        return AppColors.warningContainer;
      case 'INITIATED':
      default:
        return AppColors.infoContainer;
    }
  }

  Color get statusForegroundColor {
    switch (status) {
      case 'SUCCESS':
        return AppColors.successText;
      case 'FAILED':
        return AppColors.danger;
      case 'REFUNDED':
        return AppColors.accentOrange;
      case 'INITIATED':
      default:
        return AppColors.infoText;
    }
  }

  String get refundLabel {
    if (refundedAmount >= amount) {
      return 'Full · ₹${refundedAmount.toStringAsFixed(2)}';
    }
    if (refundedAmount > 0) {
      return 'Partial · ₹${refundedAmount.toStringAsFixed(2)}';
    }
    return 'None';
  }

  Color get refundBackgroundColor {
    if (refundedAmount >= amount) return AppColors.primaryDark;
    if (refundedAmount > 0) return AppColors.warningContainer;
    return AppColors.lightInputBackground;
  }

  Color get refundForegroundColor {
    if (refundedAmount >= amount) return AppColors.lightSurface;
    if (refundedAmount > 0) return AppColors.accentOrange;
    return AppColors.textSecondaryLight;
  }

  CustomerPaymentItem copyWith({double? refundedAmount, String? status}) {
    return CustomerPaymentItem(
      orderId: orderId,
      paymentId: paymentId,
      amount: amount,
      method: method,
      status: status ?? this.status,
      refundedAmount: refundedAmount ?? this.refundedAmount,
      date: date,
    );
  }
}

/// Model representing an audit event in the customer's timeline.
class CustomerActivityEvent {
  final String type;
  final Color dotColor;
  final String time;
  final String ip;
  final String text;
  final String jsonMetadata;
  final bool isExpanded;

  const CustomerActivityEvent({
    required this.type,
    required this.dotColor,
    required this.time,
    required this.ip,
    required this.text,
    required this.jsonMetadata,
    this.isExpanded = false,
  });

  CustomerActivityEvent copyWith({bool? isExpanded}) {
    return CustomerActivityEvent(
      type: type,
      dotColor: dotColor,
      time: time,
      ip: ip,
      text: text,
      jsonMetadata: jsonMetadata,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }
}

/// Controller managing state, modals, tabs, and data actions for CustomerDetailsView.
class CustomerDetailsController extends GetxController {
  final Logger logger = Logger();

  // ---------------------------------------------------------------------------
  // Available Tabs
  // ---------------------------------------------------------------------------
  static const List<String> tabs = [
    'Profile',
    'Subscriptions',
    'Invoices',
    'Payments',
    'Activity',
  ];

  final RxString selectedTab = 'Profile'.obs;

  // ---------------------------------------------------------------------------
  // Active Customer Profile State
  // ---------------------------------------------------------------------------
  final Rx<CustomerDetailsForm> profile = const CustomerDetailsForm(
    id: 'usr_8f3a21c9',
    name: 'Aarav Mehta',
    email: 'aarav@northwind.example',
    mobile: '+91 98765 43210',
    address: '14 MG Road, Bengaluru, Karnataka 560001',
    role: 'Customer',
    customerSince: '12.01.2025',
    totalSpent: '₹59,988',
    status: 'Active',
    hasAvatarPicture: true,
  ).obs;

  // ---------------------------------------------------------------------------
  // Notice Banner State
  // ---------------------------------------------------------------------------
  final RxString noticeMessage = ''.obs;
  bool get hasNotice => noticeMessage.value.isNotEmpty;

  // ---------------------------------------------------------------------------
  // Subscription Plan & LifeCycle State
  // ---------------------------------------------------------------------------
  final RxString subStatus = 'Active'.obs;
  final RxBool cancelledNow = false.obs;
  final RxString cancelWhen = 'end'.obs; // 'end' or 'now'

  bool get isSubActive => subStatus.value == 'Active';
  bool get isSubCancelled => subStatus.value == 'Cancelled';

  String get renewText {
    if (isSubCancelled) {
      return cancelledNow.value ? 'Ended' : 'Cancels on 10.11.2026';
    }
    return 'Auto-renew on';
  }

  String get periodEndLabel {
    if (isSubCancelled) {
      return cancelledNow.value ? 'Ended' : 'Access ends';
    }
    return 'Next renewal';
  }

  // ---------------------------------------------------------------------------
  // Invoices & Payments State
  // ---------------------------------------------------------------------------
  final RxList<CustomerInvoiceItem> invoicesList = <CustomerInvoiceItem>[
    const CustomerInvoiceItem(
      number: 'INV-2026-0187',
      issued: '10.10.2026',
      due: '17.10.2026',
      subtotalAmount: 4999.00,
      status: 'PAID',
      paidLabel: 'Paid 10.10.2026',
      period: '10.10.2026 – 10.11.2026',
    ),
    const CustomerInvoiceItem(
      number: 'INV-2026-0152',
      issued: '10.09.2026',
      due: '17.09.2026',
      subtotalAmount: 4999.00,
      status: 'PAID',
      paidLabel: 'Paid 10.09.2026',
      period: '10.09.2026 – 10.10.2026',
    ),
    const CustomerInvoiceItem(
      number: 'INV-2026-0121',
      issued: '10.08.2026',
      due: '17.08.2026',
      subtotalAmount: 4999.00,
      status: 'PAID',
      paidLabel: 'Paid 10.08.2026',
      period: '10.08.2026 – 10.09.2026',
    ),
    const CustomerInvoiceItem(
      number: 'INV-2026-0100',
      issued: '10.07.2026',
      due: '17.07.2026',
      subtotalAmount: 4999.00,
      status: 'VOID',
      paidLabel: 'Voided',
      period: '10.07.2026 – 10.08.2026',
    ),
    const CustomerInvoiceItem(
      number: 'INV-2026-0188',
      issued: '10.11.2026',
      due: '17.11.2026',
      subtotalAmount: 4999.00,
      status: 'DRAFT',
      paidLabel: 'Not yet issued',
      period: '10.11.2026 – 10.12.2026',
    ),
  ].obs;

  final Rx<CustomerInvoiceItem?> selectedInvoice = Rx<CustomerInvoiceItem?>(
    null,
  );

  final RxList<CustomerPaymentItem> paymentsList = <CustomerPaymentItem>[
    const CustomerPaymentItem(
      orderId: 'order_PkX1aB',
      paymentId: 'pay_PkX1cD',
      amount: 5898.82,
      method: 'UPI',
      status: 'SUCCESS',
      refundedAmount: 0.0,
      date: '10.10.2026',
    ),
    const CustomerPaymentItem(
      orderId: 'order_Ojm9tR',
      paymentId: 'pay_Ojm9uE',
      amount: 5898.82,
      method: 'Card',
      status: 'SUCCESS',
      refundedAmount: 1000.0,
      date: '10.09.2026',
    ),
    const CustomerPaymentItem(
      orderId: 'order_Nhg2sQ',
      paymentId: 'pay_Nhg2tW',
      amount: 5898.82,
      method: 'Net Banking',
      status: 'REFUNDED',
      refundedAmount: 5898.82,
      date: '10.08.2026',
    ),
    const CustomerPaymentItem(
      orderId: 'order_Mgf7pL',
      paymentId: 'No payment ID',
      amount: 5898.82,
      method: 'UPI',
      status: 'FAILED',
      refundedAmount: 0.0,
      date: '10.07.2026',
    ),
  ].obs;

  // ---------------------------------------------------------------------------
  // Subscription History State
  // ---------------------------------------------------------------------------
  List<CustomerSubscriptionHistoryItem> get subscriptionHistory => [
    CustomerSubscriptionHistoryItem(
      plan: 'Enterprise Plan',
      id: '#SUB-1042',
      billing: 'Monthly · ₹4,999',
      period: '10.10.2026 → 10.11.2026',
      status: subStatus.value,
      backgroundColor: isSubActive
          ? AppColors.successContainer
          : AppColors.lightInputBackground,
      foregroundColor: isSubActive
          ? AppColors.successText
          : AppColors.textSecondaryLight,
    ),
    const CustomerSubscriptionHistoryItem(
      plan: 'Growth Plan',
      id: '#SUB-0871',
      billing: 'Monthly · ₹1,499',
      period: '12.01.2025 → 10.10.2026',
      status: 'Cancelled',
      backgroundColor: AppColors.lightInputBackground,
      foregroundColor: AppColors.textSecondaryLight,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Activity Events State
  // ---------------------------------------------------------------------------
  final RxList<CustomerActivityEvent> activityEvents = <CustomerActivityEvent>[
    const CustomerActivityEvent(
      type: 'REFUND_ISSUED',
      dotColor: AppColors.accentOrange,
      time: '15.10.2026, 11:42 AM',
      ip: '203.0.113.24',
      text: 'Partial refund of ₹1,000.00 issued on pay_Ojm9uE.',
      jsonMetadata:
          '{\n  "payment_id": "pay_Ojm9uE",\n  "refund_type": "PARTIAL",\n  "amount": 100000,\n  "reason": "Goodwill credit"\n}',
    ),
    const CustomerActivityEvent(
      type: 'PAYMENT_SUCCESS',
      dotColor: AppColors.successText,
      time: '10.10.2026, 9:15 AM',
      ip: '203.0.113.7',
      text: 'Payment of ₹5,898.82 received via UPI.',
      jsonMetadata:
          '{\n  "payment_id": "pay_PkX1cD",\n  "order_id": "order_PkX1aB",\n  "amount": 589882,\n  "method": "upi"\n}',
    ),
    const CustomerActivityEvent(
      type: 'SUBSCRIPTION_CREATED',
      dotColor: AppColors.infoText,
      time: '10.10.2026, 9:12 AM',
      ip: '203.0.113.7',
      text: 'Subscribed to Enterprise Plan (monthly).',
      jsonMetadata:
          '{\n  "subscription_id": "SUB-1042",\n  "plan": "enterprise",\n  "billing_interval": "month"\n}',
    ),
    const CustomerActivityEvent(
      type: 'PROFILE_UPDATED',
      dotColor: AppColors.primaryDark,
      time: '02.06.2026, 5:03 PM',
      ip: '203.0.113.7',
      text: 'Address and mobile number were updated.',
      jsonMetadata: '{\n  "fields": ["address", "mobile_number"]\n}',
    ),
    const CustomerActivityEvent(
      type: 'USER_REGISTERED',
      dotColor: AppColors.textSecondaryLight,
      time: '12.01.2025, 10:21 AM',
      ip: '198.51.100.12',
      text: 'Customer account created.',
      jsonMetadata: '{\n  "role": "CUSTOMER",\n  "source": "web"\n}',
    ),
  ].obs;

  // ---------------------------------------------------------------------------
  // Dialog / Modal Form Controllers & Observables
  // ---------------------------------------------------------------------------
  final RxBool isEditModalOpen = false.obs;
  final TextEditingController editNameController = TextEditingController();
  final TextEditingController editEmailController = TextEditingController();
  final TextEditingController editMobileController = TextEditingController();
  final TextEditingController editAddressController = TextEditingController();
  final GlobalKey<FormState> editFormKey = GlobalKey<FormState>();

  final RxBool isCancelModalOpen = false.obs;

  final RxBool isRefundModalOpen = false.obs;
  final Rx<CustomerPaymentItem?> activeRefundPayment = Rx<CustomerPaymentItem?>(
    null,
  );
  final RxString refundType = 'full'.obs; // 'full' or 'partial'
  final TextEditingController refundAmountController = TextEditingController();
  final TextEditingController refundReasonController = TextEditingController();
  final RxString refundErrorText = ''.obs;

  @override
  void onClose() {
    final controllers = [
      editNameController,
      editEmailController,
      editMobileController,
      editAddressController,
      refundAmountController,
      refundReasonController,
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in controllers) {
        c.dispose();
      }
    });
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // Sync Profile with Inbound CustomerItem
  // ---------------------------------------------------------------------------
  void setCustomer(CustomerItem? item) {
    if (item == null) return;
    profile.value = CustomerDetailsForm(
      id: 'usr_${item.id.toString().padLeft(8, '0')}',
      name: item.name,
      email: item.email,
      mobile: item.mobile,
      address: item.address,
      role: item.roleLabel,
      customerSince: '12.01.2025',
      totalSpent: item.spent,
      status: item.status,
    );
    subStatus.value = item.status == 'Cancelled' ? 'Cancelled' : 'Active';
    logger.i('Loaded customer into CustomerDetailsController: ${item.name}');
  }

  // ---------------------------------------------------------------------------
  // Tab Switcher
  // ---------------------------------------------------------------------------
  void setTab(String tab) {
    selectedTab.value = tab;
    logger.i('Active tab changed to: $tab');
  }

  int? getTabCount(String tab) {
    switch (tab) {
      case 'Subscriptions':
        return subscriptionHistory.length;
      case 'Invoices':
        return invoicesList.length;
      case 'Payments':
        return paymentsList.length;
      case 'Activity':
        return activityEvents.length;
      case 'Profile':
      default:
        return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Notice Actions
  // ---------------------------------------------------------------------------
  void showNotice(String msg) {
    noticeMessage.value = msg;
    CustomSnackbar.showSuccess(message: msg);
  }

  void dismissNotice() {
    noticeMessage.value = '';
  }

  // ---------------------------------------------------------------------------
  // Edit Profile Actions
  // ---------------------------------------------------------------------------
  void openEditModal() {
    final cur = profile.value;
    editNameController.text = cur.name;
    editEmailController.text = cur.email;
    editMobileController.text = cur.mobile;
    editAddressController.text = cur.address;
    isEditModalOpen.value = true;
  }

  void closeEditModal() {
    isEditModalOpen.value = false;
  }

  void saveProfile() {
    if (editFormKey.currentState?.validate() ?? true) {
      profile.value = profile.value.copyWith(
        name: editNameController.text.trim(),
        email: editEmailController.text.trim(),
        mobile: editMobileController.text.trim(),
        address: editAddressController.text.trim(),
      );
      isEditModalOpen.value = false;
      showNotice('Profile updated.');
      logger.i('Customer profile updated');
    }
  }

  void removeProfilePicture() {
    profile.value = profile.value.copyWith(hasAvatarPicture: false);
    showNotice('Profile picture removed.');
  }

  // ---------------------------------------------------------------------------
  // Subscription Actions
  // ---------------------------------------------------------------------------
  void openCancelModal() {
    cancelWhen.value = 'end';
    isCancelModalOpen.value = true;
  }

  void closeCancelModal() {
    isCancelModalOpen.value = false;
  }

  void setCancelWhen(String when) {
    cancelWhen.value = when;
  }

  void confirmCancelSubscription() {
    subStatus.value = 'Cancelled';
    cancelledNow.value = cancelWhen.value == 'now';
    isCancelModalOpen.value = false;
    showNotice(
      cancelledNow.value
          ? 'Subscription cancelled immediately.'
          : 'Subscription will cancel on 10.11.2026.',
    );
    logger.i('Subscription cancelled (${cancelWhen.value})');
  }

  void reactivateSubscription() {
    subStatus.value = 'Active';
    cancelledNow.value = false;
    showNotice('Subscription reactivated.');
    logger.i('Subscription reactivated');
  }

  // ---------------------------------------------------------------------------
  // Refund Actions
  // ---------------------------------------------------------------------------
  void openRefundModal(CustomerPaymentItem payment) {
    activeRefundPayment.value = payment;
    refundType.value = 'full';
    refundAmountController.text = payment.remainingRefundable.toStringAsFixed(
      2,
    );
    refundReasonController.clear();
    refundErrorText.value = '';
    isRefundModalOpen.value = true;
  }

  void closeRefundModal() {
    isRefundModalOpen.value = false;
    activeRefundPayment.value = null;
  }

  void setRefundType(String type) {
    refundType.value = type;
    final payment = activeRefundPayment.value;
    if (payment == null) return;

    if (type == 'full') {
      refundAmountController.text = payment.remainingRefundable.toStringAsFixed(
        2,
      );
      refundErrorText.value = '';
    } else {
      refundAmountController.text = '';
    }
  }

  void confirmRefund() {
    final payment = activeRefundPayment.value;
    if (payment == null) return;

    final isFull = refundType.value == 'full';
    final amt = isFull
        ? payment.remainingRefundable
        : double.tryParse(refundAmountController.text.trim()) ?? 0.0;

    if (!isFull) {
      if (amt <= 0) {
        refundErrorText.value = 'Enter an amount greater than ₹0.00.';
        return;
      }
      if (amt > payment.remainingRefundable + 0.001) {
        refundErrorText.value =
            'Amount can’t exceed the refundable balance of ₹${payment.remainingRefundable.toStringAsFixed(2)}.';
        return;
      }
    }

    final newRefunded = payment.refundedAmount + amt;
    final newStatus = newRefunded >= payment.amount ? 'REFUNDED' : 'SUCCESS';

    final index = paymentsList.indexWhere(
      (p) => p.paymentId == payment.paymentId,
    );
    if (index != -1) {
      paymentsList[index] = payment.copyWith(
        refundedAmount: newRefunded,
        status: newStatus,
      );
    }

    // Add activity event
    activityEvents.insert(
      0,
      CustomerActivityEvent(
        type: 'REFUND_ISSUED',
        dotColor: AppColors.accentOrange,
        time: 'Just now',
        ip: '127.0.0.1',
        text:
            '${isFull ? "Full" : "Partial"} refund of ₹${amt.toStringAsFixed(2)} issued on ${payment.paymentId}.',
        jsonMetadata:
            '{\n  "payment_id": "${payment.paymentId}",\n  "refund_type": "${isFull ? "FULL" : "PARTIAL"}",\n  "amount": ${(amt * 100).toInt()},\n  "reason": "${refundReasonController.text.trim()}"\n}',
      ),
    );

    isRefundModalOpen.value = false;
    showNotice(
      'Refund of ₹${amt.toStringAsFixed(2)} issued for ${payment.paymentId}.',
    );
    logger.i('Refund processed: ₹$amt');
  }

  void confirmRefundWithDetails({
    required double amount,
    required bool isFull,
    required String reason,
  }) {
    final payment = activeRefundPayment.value;
    if (payment == null) return;

    final newRefunded = payment.refundedAmount + amount;
    final newStatus = newRefunded >= payment.amount ? 'REFUNDED' : 'SUCCESS';

    final index = paymentsList.indexWhere(
      (p) => p.paymentId == payment.paymentId,
    );
    if (index != -1) {
      paymentsList[index] = payment.copyWith(
        refundedAmount: newRefunded,
        status: newStatus,
      );
    }

    // Add activity event
    activityEvents.insert(
      0,
      CustomerActivityEvent(
        type: 'REFUND_ISSUED',
        dotColor: AppColors.accentOrange,
        time: 'Just now',
        ip: '127.0.0.1',
        text:
            '${isFull ? "Full" : "Partial"} refund of ₹${amount.toStringAsFixed(2)} issued on ${payment.paymentId}.',
        jsonMetadata:
            '{\n  "payment_id": "${payment.paymentId}",\n  "refund_type": "${isFull ? "FULL" : "PARTIAL"}",\n  "amount": ${(amount * 100).toInt()},\n  "reason": "$reason"\n}',
      ),
    );

    isRefundModalOpen.value = false;
    showNotice(
      '${isFull ? "Full" : "Partial"} refund of ₹${amount.toStringAsFixed(2)} issued.',
    );
    logger.i('Refund processed: ₹$amount');
  }

  // ---------------------------------------------------------------------------
  // Invoice Drawer Actions
  // ---------------------------------------------------------------------------
  void openInvoiceDrawer(CustomerInvoiceItem invoice) {
    selectedInvoice.value = invoice;
  }

  void closeInvoiceDrawer() {
    selectedInvoice.value = null;
  }

  void toggleEventMetadata(int index) {
    if (index >= 0 && index < activityEvents.length) {
      final current = activityEvents[index];
      activityEvents[index] = current.copyWith(isExpanded: !current.isExpanded);
    }
  }
}
