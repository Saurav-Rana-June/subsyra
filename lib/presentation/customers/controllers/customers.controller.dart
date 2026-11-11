import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Model representing an individual customer in the customer directory.
class CustomerItem {
  final int id;
  final String name;
  final String email;
  final String mobile;
  final String address;
  final String roleLabel;
  final String status;
  final String spent;

  const CustomerItem({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.address,
    required this.roleLabel,
    required this.status,
    required this.spent,
  });

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  bool get isAdmin => roleLabel.toLowerCase() == 'admin';

  Color get roleBackgroundColor =>
      isAdmin ? AppColors.primaryDark : AppColors.lightInputBackground;

  Color get roleForegroundColor =>
      isAdmin ? AppColors.lightSurface : AppColors.textPrimaryLight;

  Color get statusBackgroundColor {
    switch (status) {
      case 'Active':
        return AppColors.successContainer;
      case 'Trialing':
        return AppColors.infoContainer;
      case 'Past Due':
        return AppColors.dangerContainer;
      case 'Cancelled':
        return AppColors.lightInputBackground;
      case 'No Subscription':
      default:
        return AppColors.lightSurface;
    }
  }

  Color get statusForegroundColor {
    switch (status) {
      case 'Active':
        return AppColors.successText;
      case 'Trialing':
        return AppColors.infoText;
      case 'Past Due':
        return AppColors.dangerText;
      case 'Cancelled':
      case 'No Subscription':
      default:
        return AppColors.textSecondaryLight;
    }
  }

  BorderSide? get statusBorder {
    if (status == 'No Subscription') {
      return const BorderSide(color: AppColors.lightBorder, width: 1);
    }
    return null;
  }
}

/// Model representing a status filter pill tab with count.
class CustomerTabItem {
  final String label;
  final int count;

  const CustomerTabItem({required this.label, required this.count});
}

/// Controller managing business logic, state, reactive filtering, pagination,
/// and registration modal workflows for [CustomersScreen].
class CustomersController extends GetxController {
  final Logger logger = Logger();

  // ---------------------------------------------------------------------------
  // KPI Metrics Constants (from API contracts & analytics)
  // ---------------------------------------------------------------------------
  static const String totalCustomersValue = '1,482';
  static const String totalCustomersGrowth = '↗ 8%';
  static const String activeSubscribersValue = '1,240';
  static const String activeSubscribersSubtext = ' / 84% of total';
  static const String activeSubscribersGrowth = '↗ 9%';
  static const String arpuValue = '₹ 1,684';
  static const String arpuGrowth = '↗ 4%';
  static const String churnedValue = '242';
  static const String churnedGrowth = '16% churn';

  // ---------------------------------------------------------------------------
  // Reactive State Variables
  // ---------------------------------------------------------------------------
  final RxString selectedFilter = 'All'.obs;
  final RxString selectedRole = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxInt pageSize = 10.obs;

  final Rx<CustomerItem?> selectedCustomer = Rx<CustomerItem?>(null);

  final RxBool isModalOpen = false.obs;
  final RxString noticeMessage = 'Customer registered.'.obs;

  // ---------------------------------------------------------------------------
  // Controllers & Form Keys
  // ---------------------------------------------------------------------------
  final TextEditingController searchController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  // ---------------------------------------------------------------------------
  // In-Memory Customer Dataset
  // ---------------------------------------------------------------------------
  final RxList<CustomerItem> customersList = <CustomerItem>[
    const CustomerItem(
      id: 1,
      name: 'Aarav Mehta',
      email: 'aarav@northwind.example',
      mobile: '+91 98765 43210',
      address: '14 MG Road, Bengaluru',
      roleLabel: 'Customer',
      status: 'Active',
      spent: '₹59,988',
    ),
    const CustomerItem(
      id: 2,
      name: 'Diya Rao',
      email: 'diya@acme-studio.example',
      mobile: '+91 91234 56780',
      address: '22 Park Street, Kolkata',
      roleLabel: 'Customer',
      status: 'Active',
      spent: '₹14,990',
    ),
    const CustomerItem(
      id: 3,
      name: 'Kabir Shah',
      email: 'kabir@orbithealth.example',
      mobile: '+91 99887 76655',
      address: '7 Linking Road, Mumbai',
      roleLabel: 'Customer',
      status: 'Past Due',
      spent: '₹8,994',
    ),
    const CustomerItem(
      id: 4,
      name: 'Ishita Nair',
      email: 'ishita@brightloop.example',
      mobile: '+91 90011 22334',
      address: '31 Marine Drive, Kochi',
      roleLabel: 'Customer',
      status: 'Trialing',
      spent: '₹0',
    ),
    const CustomerItem(
      id: 5,
      name: 'Rohan Iyer',
      email: 'rohan@pinecrest.example',
      mobile: '+91 98450 11223',
      address: '5 Anna Salai, Chennai',
      roleLabel: 'Customer',
      status: 'No Subscription',
      spent: '₹0',
    ),
    const CustomerItem(
      id: 6,
      name: 'Meera Kapoor',
      email: 'meera@lumenmedia.example',
      mobile: '+91 97654 33221',
      address: '18 Hauz Khas, New Delhi',
      roleLabel: 'Customer',
      status: 'Cancelled',
      spent: '₹49,990',
    ),
    const CustomerItem(
      id: 7,
      name: 'Vikram Singh',
      email: 'vikram@vantage.example',
      mobile: '+91 98111 99887',
      address: '2 Civil Lines, Jaipur',
      roleLabel: 'Customer',
      status: 'Cancelled',
      spent: '₹17,988',
    ),
    const CustomerItem(
      id: 8,
      name: 'Ananya Das',
      email: 'ananya@kestrel.example',
      mobile: '+91 99001 44556',
      address: '44 Salt Lake, Kolkata',
      roleLabel: 'Customer',
      status: 'Active',
      spent: '₹5,988',
    ),
    const CustomerItem(
      id: 9,
      name: 'Priya Menon',
      email: 'priya@subsyra.example',
      mobile: '+91 98200 55667',
      address: 'Subsyra HQ, Pune',
      roleLabel: 'Admin',
      status: 'No Subscription',
      spent: '₹0',
    ),
    const CustomerItem(
      id: 10,
      name: 'Arjun Patel',
      email: 'arjun@helixlogistics.example',
      mobile: '+91 98250 66778',
      address: '9 CG Road, Ahmedabad',
      roleLabel: 'Customer',
      status: 'Active',
      spent: '₹29,976',
    ),
    const CustomerItem(
      id: 11,
      name: 'Neha Joshi',
      email: 'neha@sparkdesign.example',
      mobile: '+91 98220 77889',
      address: '12 FC Road, Pune',
      roleLabel: 'Customer',
      status: 'Trialing',
      spent: '₹0',
    ),
    const CustomerItem(
      id: 12,
      name: 'Rahul Verma',
      email: 'rahul@tidepool.example',
      mobile: '+91 98390 88990',
      address: '27 Hazratganj, Lucknow',
      roleLabel: 'Customer',
      status: 'Past Due',
      spent: '₹4,497',
    ),
  ].obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchInputChanged);
    logger.i('CustomersController initialized');
  }

  @override
  void onClose() {
    searchController.removeListener(_onSearchInputChanged);
    final controllers = [
      searchController,
      fullNameController,
      emailController,
      mobileController,
      passwordController,
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in controllers) {
        c.dispose();
      }
    });
    super.onClose();
  }

  void _onSearchInputChanged() {
    searchQuery.value = searchController.text.trim();
    currentPage.value = 1;
  }

  // ---------------------------------------------------------------------------
  // Filtered and Paginated Accessors
  // ---------------------------------------------------------------------------
  List<CustomerItem> get filteredCustomers {
    final query = searchQuery.value.toLowerCase();
    final filter = selectedFilter.value;
    final role = selectedRole.value;

    return customersList.where((customer) {
      // 1. Subscription Status filter
      final matchesStatus =
          filter == 'All' ||
          customer.status.toLowerCase() == filter.toLowerCase();

      // 2. Role filter
      final matchesRole =
          role == 'All' ||
          customer.roleLabel.toLowerCase() == role.toLowerCase();

      // 3. Search query
      final matchesSearch =
          query.isEmpty ||
          customer.name.toLowerCase().contains(query) ||
          customer.email.toLowerCase().contains(query) ||
          customer.mobile.toLowerCase().contains(query);

      return matchesStatus && matchesRole && matchesSearch;
    }).toList();
  }

  int get totalFilteredCount => filteredCustomers.length;

  int get totalPages {
    if (totalFilteredCount == 0) return 1;
    return (totalFilteredCount / pageSize.value).ceil().clamp(1, 9999);
  }

  int get effectivePage => currentPage.value.clamp(1, totalPages);

  List<CustomerItem> get paginatedCustomers {
    final list = filteredCustomers;
    if (list.isEmpty) return const [];
    final start = (effectivePage - 1) * pageSize.value;
    final end = min(start + pageSize.value, list.length);
    if (start >= list.length) return const [];
    return list.sublist(start, end);
  }

  String get rangeLabel {
    final total = totalFilteredCount;
    if (total == 0) return 'No results';
    final start = (effectivePage - 1) * pageSize.value + 1;
    final end = min(
      (effectivePage - 1) * pageSize.value + pageSize.value,
      total,
    );
    return 'Showing $start–$end of $total customers';
  }

  bool get canGoPrev => effectivePage > 1;
  bool get canGoNext => effectivePage < totalPages;

  // ---------------------------------------------------------------------------
  // Status Filter Tabs
  // ---------------------------------------------------------------------------
  static const List<String> statusFilterTabs = [
    'All',
    'Active',
    'Trialing',
    'Past Due',
    'Cancelled',
    'No Subscription',
  ];

  /// Computes the number of customer records for a given filter tab label.
  int getTabCount(String tabLabel) {
    if (tabLabel == 'All') return customersList.length;
    return customersList
        .where((c) => c.status.toLowerCase() == tabLabel.toLowerCase())
        .length;
  }

  /// Sets the active lifecycle status filter tab.
  void setFilter(String filter) {
    onFilterChanged(filter);
  }

  List<CustomerTabItem> get statusTabs {
    return statusFilterTabs.map((label) {
      return CustomerTabItem(label: label, count: getTabCount(label));
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // Action Handlers
  // ---------------------------------------------------------------------------
  void onFilterChanged(String filter) {
    selectedFilter.value = filter;
    currentPage.value = 1;
    logger.i('Subscription filter changed to: $filter');
  }

  void onRoleChanged(String role) {
    selectedRole.value = role;
    currentPage.value = 1;
    logger.i('Role filter changed to: $role');
  }

  void onPageSizeChanged(int size) {
    pageSize.value = size;
    currentPage.value = 1;
    logger.i('Page size changed to: $size');
  }

  void prevPage() {
    if (canGoPrev) {
      currentPage.value = effectivePage - 1;
    }
  }

  void previousPage() => prevPage();

  void nextPage() {
    if (canGoNext) {
      currentPage.value = effectivePage + 1;
    }
  }

  void setPage(int page) {
    currentPage.value = page.clamp(1, totalPages);
    logger.i('Customer page set to: $page');
  }

  void openRegisterModal() {
    fullNameController.clear();
    emailController.clear();
    mobileController.clear();
    passwordController.clear();
    isModalOpen.value = true;
  }

  void closeRegisterModal() {
    isModalOpen.value = false;
  }

  void registerCustomer() {
    final name = fullNameController.text.trim();
    final email = emailController.text.trim();
    final mobile = mobileController.text.trim();

    if (name.isEmpty || email.isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please enter customer name and valid email.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.dangerContainer,
        colorText: AppColors.dangerText,
      );
      return;
    }

    final newId = customersList.length + 1;
    final newCustomer = CustomerItem(
      id: newId,
      name: name,
      email: email,
      mobile: mobile.isEmpty ? '+91 99999 88888' : mobile,
      address: 'Bengaluru, India',
      roleLabel: 'Customer',
      status: 'No Subscription',
      spent: '₹0',
    );

    customersList.insert(0, newCustomer);
    isModalOpen.value = false;
    noticeMessage.value = 'Customer registered.';
    CustomSnackbar.showSuccess(message: 'Customer registered.');
    logger.i('Customer registered: ${newCustomer.name} (${newCustomer.email})');
  }

  void dismissNotice() {
    noticeMessage.value = '';
  }

  void selectCustomer(CustomerItem? item) {
    selectedCustomer.value = item;
    if (item != null) {
      logger.i('Selected customer for 360° details: ${item.name}');
    }
  }

  void clearSelectedCustomer() {
    selectedCustomer.value = null;
    logger.i('Cleared selected customer, returned to customer directory');
  }

  void handleCustomerAction(String action, CustomerItem customer) {
    logger.i('Action "$action" triggered for customer ${customer.name}');
    switch (action) {
      case 'View 360° Details':
        selectCustomer(customer);
        break;
      case 'Edit Customer':
        fullNameController.text = customer.name;
        emailController.text = customer.email;
        mobileController.text = customer.mobile;
        isModalOpen.value = true;
        break;
      case 'Manage Subscriptions':
        Get.snackbar(
          'Manage Subscription',
          'Managing subscription for ${customer.name}',
          snackPosition: SnackPosition.BOTTOM,
        );
        break;
      case 'Issue Refund':
        Get.snackbar(
          'Issue Refund',
          'Opening refund dialog for ${customer.name} (Total spent: ${customer.spent})',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.dangerContainer,
          colorText: AppColors.dangerText,
        );
        break;
    }
  }
}
