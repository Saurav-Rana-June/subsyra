import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';
import 'package:subsyra/data/extensions/spacing.extension.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Root Dashboard Screen setup for Subsyra.
///
/// Features:
/// - Collapsible Sidebar Navigation with Subsyra's Subscription & Billing suite
/// - Responsive layout (Sidebar on Desktop, Drawer on Tablet/Mobile)
/// - Top Header with Search, Notifications, and Profile
/// - KPI metric cards (Active Subscriptions, MRR, Paid Invoices, Churn)
/// - Recent Subscriptions data table overview
class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final isTablet = MediaQuery.of(context).size.width >= 600 &&
        MediaQuery.of(context).size.width < 1024;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      // Drawer on Mobile / Tablet
      drawer: isDesktop
          ? null
          : Drawer(
              child: Obx(
                () => CustomSidebar(
                  isCollapsed: false,
                  currentRoute: controller.currentRoute.value,
                  onItemSelected: (item) {
                    controller.onNavigate(item.route);
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),
      body: SafeArea(
        child: Row(
          children: [
            // Collapsible Sidebar (Desktop)
            if (isDesktop)
              Obx(
                () => CustomSidebar(
                  isCollapsed: controller.isSidebarCollapsed.value,
                  onToggleCollapse: controller.toggleSidebar,
                  currentRoute: controller.currentRoute.value,
                  onItemSelected: (item) => controller.onNavigate(item.route),
                ),
              ),

            // Main Content Area
            Expanded(
              child: Column(
                children: [
                  // Top Header
                  _buildHeader(context, isDesktop),

                  // Scrollable Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 32 : 16,
                        vertical: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Welcome & Time Period Row
                          _buildWelcomeSection(context),
                          Spacing.s24.h,

                          // 4 Subsyra KPI Cards
                          _buildKpiMetricsGrid(context, isDesktop, isTablet),
                          Spacing.s28.h,

                          // Recent Activity / Subscriptions Table Preview
                          _buildSubscriptionsOverviewCard(context),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top Header
  // ---------------------------------------------------------------------------
  Widget _buildHeader(BuildContext context, bool isDesktop) {
    return Container(
      height: 70,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE5E7EB),
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: [
          if (!isDesktop)
            IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF374151)),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),

          // Route Title / Breadcrumb
          Obx(() {
            final routeName = _getRouteTitle(controller.currentRoute.value);
            return Text(
              routeName,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111827),
              ),
            );
          }),

          const Spacer(),

          // Search Field (Desktop)
          if (isDesktop)
            SizedBox(
              width: 260,
              height: 40,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search subscriptions, plans...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF9CA3AF),
                  ),
                  prefixIcon: const Icon(
                    AppIcons.search,
                    size: 16,
                    color: Color(0xFF9CA3AF),
                  ),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  fillColor: const Color(0xFFF3F4F6),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          if (isDesktop) const SizedBox(width: 16),

          // Notification Icon with badge
          Stack(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  AppIcons.notifications,
                  size: 20,
                  color: Color(0xFF6B7280),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),

          // User Avatar
          CircleAvatar(
            radius: 17,
            backgroundColor: const Color(0xFFFA8C16),
            child: Text(
              'A',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Welcome Section
  // ---------------------------------------------------------------------------
  Widget _buildWelcomeSection(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back, Admin 👋',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Here is the latest snapshot of your subscription performance.',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(AppIcons.calendar, size: 15, color: Color(0xFF6B7280)),
              const SizedBox(width: 8),
              Text(
                'Last 30 Days',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF374151),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // KPI Metrics Grid
  // ---------------------------------------------------------------------------
  Widget _buildKpiMetricsGrid(
    BuildContext context,
    bool isDesktop,
    bool isTablet,
  ) {
    final cards = [
      _buildKpiCard(
        title: 'Active Subscriptions',
        value: '1,420',
        changeText: '+12.4%',
        isPositive: true,
        icon: AppIcons.subscriptions,
        iconBg: const Color(0xFFFFF7ED),
        iconColor: const Color(0xFFFA8C16),
      ),
      _buildKpiCard(
        title: 'Monthly Recurring (MRR)',
        value: '\$48,250',
        changeText: '+8.6%',
        isPositive: true,
        icon: AppIcons.revenue,
        iconBg: const Color(0xFFECFDF5),
        iconColor: const Color(0xFF10B981),
      ),
      _buildKpiCard(
        title: 'Paid Invoices',
        value: '98.2%',
        changeText: '385 paid',
        isPositive: true,
        icon: AppIcons.invoices,
        iconBg: const Color(0xFFEFF6FF),
        iconColor: const Color(0xFF3B82F6),
      ),
      _buildKpiCard(
        title: 'Monthly Churn Rate',
        value: '1.4%',
        changeText: '-0.3%',
        isPositive: true, // Lower churn is good
        icon: AppIcons.trendDown,
        iconBg: const Color(0xFFFEF2F2),
        iconColor: const Color(0xFFEF4444),
      ),
    ];

    if (isDesktop) {
      return Row(
        children: cards
            .map((card) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: card,
                  ),
                ))
            .toList(),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      final crossAxisCount = isTablet ? 2 : 1;
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: crossAxisCount,
        childAspectRatio: isTablet ? 2.2 : 2.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: cards,
      );
    });
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String changeText,
    required bool isPositive,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B7280),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isPositive
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  changeText,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isPositive
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Subscriptions Overview Table
  // ---------------------------------------------------------------------------
  Widget _buildSubscriptionsOverviewCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Subscriptions',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
              ),
              TextButton(
                onPressed: () => controller.onNavigate(Routes.subscriptions),
                child: Text(
                  'View All',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFFA8C16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(const Color(0xFFF9FAFB)),
              columns: const [
                DataColumn(label: Text('Customer')),
                DataColumn(label: Text('Plan')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Amount')),
                DataColumn(label: Text('Next Renewal')),
              ],
              rows: [
                _buildTableRow(
                  'Acme Corp',
                  'Enterprise Yearly',
                  'Active',
                  '\$1,200/yr',
                  'Nov 12, 2026',
                  const Color(0xFF10B981),
                ),
                _buildTableRow(
                  'TechFlow Inc.',
                  'Pro Monthly',
                  'Active',
                  '\$149/mo',
                  'Nov 04, 2026',
                  const Color(0xFF10B981),
                ),
                _buildTableRow(
                  'Apex Global',
                  'Starter Monthly',
                  'Renewing',
                  '\$49/mo',
                  'Oct 28, 2026',
                  const Color(0xFFFA8C16),
                ),
                _buildTableRow(
                  'Nexus Studio',
                  'Pro Yearly',
                  'Past Due',
                  '\$990/yr',
                  'Oct 20, 2026',
                  const Color(0xFFEF4444),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildTableRow(
    String customer,
    String plan,
    String status,
    String amount,
    String renewalDate,
    Color statusColor,
  ) {
    return DataRow(
      cells: [
        DataCell(Text(
          customer,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
        )),
        DataCell(Text(
          plan,
          style: GoogleFonts.poppins(fontSize: 13),
        )),
        DataCell(Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: statusColor,
            ),
          ),
        )),
        DataCell(Text(
          amount,
          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
        )),
        DataCell(Text(
          renewalDate,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            color: const Color(0xFF6B7280),
          ),
        )),
      ],
    );
  }

  String _getRouteTitle(String route) {
    switch (route) {
      case Routes.subscriptions:
        return 'Subscriptions';
      case Routes.plans:
        return 'Plans & Pricing';
      case Routes.customers:
        return 'Customers';
      case Routes.invoices:
        return 'Invoices & Billing';
      case Routes.payments:
        return 'Payments';
      case Routes.analytics:
        return 'Revenue Analytics';
      case Routes.settings:
        return 'Settings';
      case Routes.dashboard:
      default:
        return 'Dashboard Overview';
    }
  }
}
