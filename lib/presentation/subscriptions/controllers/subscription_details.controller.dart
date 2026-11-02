import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';

/// Timeline event data structure for subscription activity tracking.
class SubscriptionActivityEvent {
  final String title;
  final String text;
  final String date;
  final Color dotColor;
  final Color ringColor;
  final bool hasLine;

  const SubscriptionActivityEvent({
    required this.title,
    required this.text,
    required this.date,
    required this.dotColor,
    required this.ringColor,
    required this.hasLine,
  });
}

/// Invoice line data structure for billing history table.
class SubscriptionInvoiceRecord {
  final String id;
  final String date;
  final String amount;
  final String status;

  const SubscriptionInvoiceRecord({
    required this.id,
    required this.date,
    required this.amount,
    required this.status,
  });
}

/// Controller managing business logic, active subscription state, and actions
/// for the Subscription Details view.
///
/// Adheres strictly to the `clean_code` architecture:
/// - Provides centralized data formatting and metadata mapping
/// - Handles dialog confirmations and navigation actions
/// - Zero UI or theme hardcoding.
class SubscriptionDetailsController extends GetxController {
  // ---------------------------------------------------------------------------
  // Reactive States
  // ---------------------------------------------------------------------------
  final Rx<SubscriptionItem?> currentSubscription = Rx<SubscriptionItem?>(null);

  // ---------------------------------------------------------------------------
  // Static Mock Invoices & Timeline Data
  // ---------------------------------------------------------------------------
  static const List<SubscriptionInvoiceRecord> defaultInvoices = [
    SubscriptionInvoiceRecord(
      id: 'INV-2026-0108',
      date: '10.10.2026',
      amount: '₹4,999.00',
      status: 'Paid',
    ),
    SubscriptionInvoiceRecord(
      id: 'INV-2026-0097',
      date: '10.09.2026',
      amount: '₹4,999.00',
      status: 'Paid',
    ),
    SubscriptionInvoiceRecord(
      id: 'INV-2026-0086',
      date: '10.08.2026',
      amount: '₹4,999.00',
      status: 'Paid',
    ),
    SubscriptionInvoiceRecord(
      id: 'INV-2026-0075',
      date: '10.07.2026',
      amount: '₹4,999.00',
      status: 'Paid',
    ),
  ];

  static const List<SubscriptionActivityEvent> defaultEvents = [
    SubscriptionActivityEvent(
      title: 'Downgrade scheduled',
      text: 'Plan will change to Growth at the end of this cycle.',
      date: '24.10.2026',
      dotColor: AppColors.accentOrange,
      ringColor: AppColors.warningContainer,
      hasLine: true,
    ),
    SubscriptionActivityEvent(
      title: 'Subscription renewed',
      text: '₹4,999 paid, invoice INV-2026-0108.',
      date: '10.10.2026',
      dotColor: AppColors.primaryDark,
      ringColor: AppColors.lightBorder,
      hasLine: true,
    ),
    SubscriptionActivityEvent(
      title: 'Subscription renewed',
      text: '₹4,999 paid, invoice INV-2026-0097.',
      date: '10.09.2026',
      dotColor: AppColors.primaryDark,
      ringColor: AppColors.lightBorder,
      hasLine: true,
    ),
    SubscriptionActivityEvent(
      title: 'Subscription created',
      text: 'Started on the Enterprise plan.',
      date: '10.03.2026',
      dotColor: AppColors.primaryDark,
      ringColor: AppColors.lightBorder,
      hasLine: false,
    ),
  ];

  final RxList<SubscriptionInvoiceRecord> invoices =
      RxList<SubscriptionInvoiceRecord>(defaultInvoices);

  final RxList<SubscriptionActivityEvent> events =
      RxList<SubscriptionActivityEvent>(defaultEvents);

  // ---------------------------------------------------------------------------
  // Subscription Resolution & Getters
  // ---------------------------------------------------------------------------
  void setSubscription(SubscriptionItem? sub) {
    currentSubscription.value = sub;
  }

  SubscriptionItem get resolvedSubscription {
    if (currentSubscription.value != null) {
      return currentSubscription.value!;
    }
    if (Get.isRegistered<SubscriptionsController>()) {
      final parent = Get.find<SubscriptionsController>();
      if (parent.selectedSubscription.value != null) {
        return parent.selectedSubscription.value!;
      }
    }
    return SubscriptionsController.defaultSubscriptions.first;
  }

  String get cleanPrice {
    final raw = resolvedSubscription.price;
    return raw.contains('/') ? raw.split('/').first.trim() : raw;
  }

  String get cadenceUnit {
    return resolvedSubscription.cadence.toLowerCase() == 'annual'
        ? '/ year'
        : '/ month';
  }

  String get customerInitial {
    final customer = resolvedSubscription.customer;
    return customer.isNotEmpty ? customer[0].toUpperCase() : 'N';
  }

  String get customerEmail {
    final slug = resolvedSubscription.customer
        .toLowerCase()
        .replaceAll(' ', '')
        .replaceAll('.', '');
    return 'billing@$slug.example';
  }

  List<Map<String, String>> get leftMetadataFields {
    final sub = resolvedSubscription;
    return [
      {'label': 'Subscription ID', 'value': sub.id},
      {
        'label': 'Billing cadence',
        'value':
            '${sub.cadence} (every 1 ${sub.cadence.toLowerCase() == 'annual' ? 'year' : 'month'})',
      },
      {
        'label': 'Current cycle',
        'value': sub.cycle.contains('→')
            ? sub.cycle
            : '10.10.2026 → 10.11.2026',
      },
      {'label': 'Auto-renew', 'value': sub.renew.contains('On') ? 'On' : 'Off'},
      {'label': 'Customer since', 'value': '10.03.2026'},
    ];
  }

  List<Map<String, String>> get rightMetadataFields {
    final sub = resolvedSubscription;
    return [
      {'label': 'Plan', 'value': sub.plan},
      {'label': 'Price', 'value': '${sub.price} / month'},
      {'label': 'Next renewal', 'value': '10.11.2026'},
      {'label': 'Scheduled change', 'value': 'Growth on 10.11.2026'},
    ];
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------
  void onKeepCurrentPlan() {
    if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().onKeepCurrentPlan();
    } else {
      Get.snackbar(
        'Downgrade Cancelled',
        'The scheduled plan downgrade has been cancelled.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryDark,
        colorText: AppColors.lightSurface,
        margin: const EdgeInsets.all(16),
        borderRadius: AppRadius.input,
      );
    }
  }

  void onChangePlan() {
    if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().onChangePlan();
    } else {
      Get.snackbar(
        'Change Plan',
        'Opening plan comparison modal...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryDark,
        colorText: AppColors.lightSurface,
        margin: const EdgeInsets.all(16),
        borderRadius: AppRadius.input,
      );
    }
  }

  void onViewInvoices() {
    if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().onViewInvoices();
    } else {
      Get.snackbar(
        'Billing Invoices',
        'Navigating to Invoices management screen...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryDark,
        colorText: AppColors.lightSurface,
        margin: const EdgeInsets.all(16),
        borderRadius: AppRadius.input,
      );
    }
  }

  void onViewInvoicesForItem(SubscriptionItem item) {
    if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().onViewInvoicesForItem(item);
    } else {
      Get.snackbar(
        'Downloading Invoice',
        'Downloading PDF receipt for invoice ${item.id}...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryDark,
        colorText: AppColors.lightSurface,
        margin: const EdgeInsets.all(16),
        borderRadius: AppRadius.input,
      );
    }
  }

  void onCancelSubscriptionForItem(SubscriptionItem item) {
    if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().onCancelSubscriptionForItem(item);
    } else {
      Get.snackbar(
        'Subscription Cancelled',
        'Subscription ${item.id} has been cancelled.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.dangerText,
        colorText: AppColors.lightSurface,
        margin: const EdgeInsets.all(16),
        borderRadius: AppRadius.input,
      );
    }
  }

  void onUpdatePaymentMethod(SubscriptionItem item) {
    if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().onUpdatePaymentMethod(item);
    } else {
      Get.snackbar(
        'Payment Method',
        'Updating card details for ${item.customer}...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryDark,
        colorText: AppColors.lightSurface,
        margin: const EdgeInsets.all(16),
        borderRadius: AppRadius.input,
      );
    }
  }

  void onViewCustomerProfile(String customer) {
    Get.snackbar(
      'Customer Profile',
      'Navigating to profile for $customer...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryDark,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }
}
