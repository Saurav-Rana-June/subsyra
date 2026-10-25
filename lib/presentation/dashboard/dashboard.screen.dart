import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Data model for Subscription Summary table row.
class SubscriptionRow {
  final String name;
  final String date;
  final String status;
  final Color bg;
  final Color fg;

  const SubscriptionRow({
    required this.name,
    required this.date,
    required this.status,
    required this.bg,
    required this.fg,
  });
}

/// Data model for Subscription Status bar chart item.
class StatusBarItem {
  final double heightFactor;
  final String percentage;
  final String label;

  const StatusBarItem({
    required this.heightFactor,
    required this.percentage,
    required this.label,
  });
}

/// Subsyra Dashboard Screen.
///
/// Implements the exact layout, color scheme, typography, and responsive
/// structure specified in the HTML/CSS mockup:
/// - 240px collapsible sidebar with Subsyra suite
/// - 80px high topbar with search, notifications, and dark account icon
/// - 4 KPI metrics: Monthly Recurring Revenue ($50,000), Active Subscriptions (1,240/1,500),
///   Churn Rate (2.4%), Overdue Invoices (18/240)
/// - Subscription summary data table with status pills
/// - Subscription Status 4-column bar chart with 0-100 Y-axis
class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  static const List<SubscriptionRow> subscriptionRows = [
    SubscriptionRow(
      name: 'Northwind Labs',
      date: '25.12.26',
      status: 'Active',
      bg: Color(0xFFE8F8EE),
      fg: Color(0xFF15803D),
    ),
    SubscriptionRow(
      name: 'Acme Studio',
      date: '24.11.26',
      status: 'Active',
      bg: Color(0xFFE8F8EE),
      fg: Color(0xFF15803D),
    ),
    SubscriptionRow(
      name: 'Brightloop Co.',
      date: '01.11.26',
      status: 'Renewing',
      bg: Color(0xFFEFF6FF),
      fg: Color(0xFF1D4ED8),
    ),
    SubscriptionRow(
      name: 'Kestrel Analytics',
      date: '07.12.26',
      status: 'Active',
      bg: Color(0xFFE8F8EE),
      fg: Color(0xFF15803D),
    ),
    SubscriptionRow(
      name: 'Orbit Health',
      date: '19.11.26',
      status: 'Paused',
      bg: Color(0xFFFFF0E6),
      fg: Color(0xFFC2410C),
    ),
    SubscriptionRow(
      name: 'Pinecrest Retail',
      date: '26.12.26',
      status: 'Active',
      bg: Color(0xFFE8F8EE),
      fg: Color(0xFF15803D),
    ),
    SubscriptionRow(
      name: 'Lumen Media',
      date: '12.11.26',
      status: 'Cancelled',
      bg: Color(0xFFFDE8E8),
      fg: Color(0xFFB91C1C),
    ),
    SubscriptionRow(
      name: 'Vantage Cloud',
      date: '30.11.26',
      status: 'Renewing',
      bg: Color(0xFFEFF6FF),
      fg: Color(0xFF1D4ED8),
    ),
  ];

  static const List<StatusBarItem> statusBars = [
    StatusBarItem(heightFactor: 0.72, percentage: '72%', label: 'Active'),
    StatusBarItem(heightFactor: 0.14, percentage: '14%', label: 'Renewing'),
    StatusBarItem(heightFactor: 0.08, percentage: '8%', label: 'Paused'),
    StatusBarItem(heightFactor: 0.06, percentage: '6%', label: 'Cancelled'),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;

    return Scaffold(
      backgroundColor: Colors.white,
      // Slide-out Drawer for screens <= 960px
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Collapsible Sidebar (Desktop)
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
                  // Topbar (80px high, border bottom #e9eaee)
                  _buildTopbar(context, isDesktop),

                  // Scrollable Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 32 : 16,
                        vertical: isDesktop ? 24 : 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Overview Header Row
                          _buildOverviewHeaderRow(context),
                          const SizedBox(height: 24),

                          // 4 KPI Cards
                          _buildKpiCards(context, isDesktop),
                          const SizedBox(height: 24),

                          // Lower Row: Subscription summary + Subscription Status
                          _buildLowerRow(context, isDesktop),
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
  // 1. Topbar
  // ---------------------------------------------------------------------------
  Widget _buildTopbar(BuildContext context, bool isDesktop) {
    return Container(
      height: 80,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9EAEE), width: 1.0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Menu button (mobile/tablet) + Page Title
          Expanded(
            child: Row(
              children: [
                if (!isDesktop) ...[
                  IconButton(
                    icon: const Icon(Icons.menu, color: Color(0xFF111827)),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    'Dashboard',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: isDesktop ? 26 : 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Right Controls (Search + Notifications + Account)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Search input (Desktop only)
              if (isDesktop) ...[
                Container(
                  width: 256,
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.search,
                        size: 16,
                        color: Color(0xFF5B6070),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            hintStyle: GoogleFonts.poppins(
                              fontSize: 13,
                              color: const Color(0xFF5B6070),
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF111827),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
              ],

              // Notifications Button (44x44, border: 1px solid #e9eaee, rounded 12)
              InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(12),
                hoverColor: const Color(0xFFECEEF1),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE9EAEE)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.bell,
                    size: 18,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Account Menu Button (44x44, solid #0a0a0a, white user icon)
              InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.user,
                    size: 18,
                    color: Colors.white,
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
  // 2. Overview Header Row
  // ---------------------------------------------------------------------------
  Widget _buildOverviewHeaderRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Overview',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF111827),
            ),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(12),
          hoverColor: const Color(0xFFECEEF1),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Last 30 Days',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF111827),
                  ),
                ),
                const SizedBox(width: 24),
                const Icon(
                  LucideIcons.chevronDown,
                  size: 14,
                  color: Color(0xFF111827),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3. KPI Cards Grid
  // ---------------------------------------------------------------------------
  Widget _buildKpiCards(BuildContext context, bool isDesktop) {
    final card1 = _buildKpiCard(
      icon: LucideIcons.barChart2,
      badgeText: '↗ 12%',
      badgeBg: const Color(0xFFE8F8EE),
      badgeFg: const Color(0xFF15803D),
      title: 'Monthly Recurring Revenue',
      mainValue: '\$ 50,000',
    );

    final card2 = _buildKpiCard(
      icon: LucideIcons.refreshCw,
      badgeText: '↗ 9%',
      badgeBg: const Color(0xFFE8F8EE),
      badgeFg: const Color(0xFF15803D),
      title: 'Active Subscriptions',
      mainValue: '1,240',
      subValue: ' / 1,500',
    );

    final card3 = _buildKpiCard(
      icon: LucideIcons.trendingUp,
      badgeText: '↗ 5%',
      badgeBg: const Color(0xFFFDE8E8),
      badgeFg: const Color(0xFFB91C1C),
      title: 'Churn Rate',
      mainValue: '2.4',
      subValue: ' %',
    );

    final card4 = _buildKpiCard(
      icon: LucideIcons.fileText,
      badgeText: '↘ 15%',
      badgeBg: const Color(0xFFE8F8EE),
      badgeFg: const Color(0xFF15803D),
      title: 'Overdue Invoices',
      mainValue: '18',
      subValue: ' / 240',
    );

    if (isDesktop) {
      return Row(
        children: [
          Expanded(child: card1),
          const SizedBox(width: 16),
          Expanded(child: card2),
          const SizedBox(width: 16),
          Expanded(child: card3),
          const SizedBox(width: 16),
          Expanded(child: card4),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 540;
        if (isTablet) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: 16),
                  Expanded(child: card2),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: card3),
                  const SizedBox(width: 16),
                  Expanded(child: card4),
                ],
              ),
            ],
          );
        }
        return Column(
          children: [
            card1,
            const SizedBox(height: 12),
            card2,
            const SizedBox(height: 12),
            card3,
            const SizedBox(height: 12),
            card4,
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required IconData icon,
    required String badgeText,
    required Color badgeBg,
    required Color badgeFg,
    required String title,
    required String mainValue,
    String? subValue,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9EAEE)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Icon container + Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE9EAEE)),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 18, color: const Color(0xFF111827)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeText,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Label
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF5B6070),
            ),
          ),
          const SizedBox(height: 4),

          // Value
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  mainValue,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: const Color(0xFF111827),
                  ),
                ),
                if (subValue != null)
                  Text(
                    subValue,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF5B6070),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Lower Row: Subscription Summary + Subscription Status
  // ---------------------------------------------------------------------------
  Widget _buildLowerRow(BuildContext context, bool isDesktop) {
    if (isDesktop) {
      return const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Subscription summary table (flex: 1.2)
          Expanded(flex: 6, child: _SubscriptionSummaryCard()),
          SizedBox(width: 16),

          // Right: Subscription status bar chart (flex: 1.0)
          Expanded(flex: 5, child: _SubscriptionStatusChartCard()),
        ],
      );
    }

    return const Column(
      children: [
        _SubscriptionSummaryCard(),
        SizedBox(height: 16),
        _SubscriptionStatusChartCard(),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Subscription Summary Card
// -----------------------------------------------------------------------------
class _SubscriptionSummaryCard extends StatelessWidget {
  const _SubscriptionSummaryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9EAEE)),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Subscription summary',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF111827),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(12),
                hoverColor: const Color(0xFFECEEF1),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Plan',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Icon(
                        LucideIcons.chevronDown,
                        size: 14,
                        color: Color(0xFF111827),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Horizontally Scrollable Table
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 440,
              child: Column(
                children: [
                  // Table Header
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Color(0xFFE9EAEE),
                          width: 1.0,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 7,
                          child: Text(
                            'Customer',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF5B6070),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 5,
                          child: Text(
                            'Renewal Date',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF5B6070),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 5,
                          child: Text(
                            'Status',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF5B6070),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Table Rows
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: DashboardScreen.subscriptionRows.length,
                    itemBuilder: (context, index) {
                      final row = DashboardScreen.subscriptionRows[index];
                      return InkWell(
                        onTap: () {},
                        hoverColor: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox(
                          height: 40,
                          child: Row(
                            children: [
                              // Customer name
                              Expanded(
                                flex: 7,
                                child: Text(
                                  row.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF111827),
                                  ),
                                ),
                              ),

                              // Renewal Date
                              Expanded(
                                flex: 5,
                                child: Text(
                                  row.date,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: const Color(0xFF111827),
                                  ),
                                ),
                              ),

                              // Status Badge
                              Expanded(
                                flex: 5,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 62,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: row.bg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      row.status,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: row.fg,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Subscription Status Chart Card
// -----------------------------------------------------------------------------
class _SubscriptionStatusChartCard extends StatelessWidget {
  const _SubscriptionStatusChartCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9EAEE)),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Subscription Status',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF111827),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(12),
                hoverColor: const Color(0xFFECEEF1),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'All',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Icon(
                        LucideIcons.chevronDown,
                        size: 14,
                        color: Color(0xFF111827),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Chart Body: Y-Axis + 4 Bar Columns
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Y-Axis labels (100, 80, 60, 40, 20, 0)
              SizedBox(
                height: 288,
                width: 28,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _YAxisLabel('100'),
                    _YAxisLabel('80'),
                    _YAxisLabel('60'),
                    _YAxisLabel('40'),
                    _YAxisLabel('20'),
                    _YAxisLabel('0'),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Bars + Percentage & Label Row
              Expanded(
                child: Column(
                  children: [
                    // The 4 Bar Tracks
                    SizedBox(
                      height: 288,
                      child: Row(
                        children: DashboardScreen.statusBars.map((bar) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: bar.heightFactor,
                                  widthFactor: 1.0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF9A2E),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Label & Percentage Row below bars
                    Row(
                      children: DashboardScreen.statusBars.map((bar) {
                        return Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                bar.percentage,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF111827),
                                ),
                              ),
                              Text(
                                bar.label,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF5B6070),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _YAxisLabel extends StatelessWidget {
  final String text;
  const _YAxisLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF5B6070),
      ),
    );
  }
}
