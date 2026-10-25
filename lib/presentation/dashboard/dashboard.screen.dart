import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Subsyra Dashboard Screen.
///
/// Follows Clean Architecture and the screen clean code rule:
/// contains purely declarative UI broken into focused, reusable helper methods.
/// All data models, datasets, and reactive state are owned by [DashboardController].
class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  /// Backwards-compatible aliases for external callers and widget tests
  static List<SubscriptionRow> get subscriptionRows =>
      DashboardController.subscriptionRows;
  static List<StatusBarItem> get statusBars => DashboardController.statusBars;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: isDesktop ? null : _buildDrawer(context),
      body: SafeArea(
        child: _buildBody(context, isDesktop: isDesktop),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top-Level Layout Builders
  // ---------------------------------------------------------------------------
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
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
    );
  }

  Widget _buildBody(BuildContext context, {required bool isDesktop}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isDesktop) _buildSidebar(context),
        Expanded(child: _buildMainColumn(context, isDesktop: isDesktop)),
      ],
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Obx(
      () => CustomSidebar(
        isCollapsed: controller.isSidebarCollapsed.value,
        onToggleCollapse: controller.toggleSidebar,
        currentRoute: controller.currentRoute.value,
        onItemSelected: (item) => controller.onNavigate(item.route),
      ),
    );
  }

  Widget _buildMainColumn(BuildContext context, {required bool isDesktop}) {
    return Column(
      children: [
        _buildTopbar(context, isDesktop: isDesktop),
        Expanded(
          child: _buildScrollableContent(context, isDesktop: isDesktop),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Topbar Helper Methods
  // ---------------------------------------------------------------------------
  Widget _buildTopbar(BuildContext context, {required bool isDesktop}) {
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
          _buildTopbarTitle(context, isDesktop: isDesktop),
          const SizedBox(width: 8),
          _buildTopbarActions(isDesktop: isDesktop),
        ],
      ),
    );
  }

  Widget _buildTopbarTitle(BuildContext context, {required bool isDesktop}) {
    return Expanded(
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
    );
  }

  Widget _buildTopbarActions({required bool isDesktop}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isDesktop) ...[
          _buildSearchInput(),
          const SizedBox(width: 12),
        ],
        _buildNotificationButton(),
        const SizedBox(width: 12),
        _buildAccountButton(),
      ],
    );
  }

  Widget _buildSearchInput() {
    return Container(
      width: 256,
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.search, size: 16, color: Color(0xFF5B6070)),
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
    );
  }

  Widget _buildNotificationButton() {
    return InkWell(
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
        child: const Icon(LucideIcons.bell, size: 18, color: Color(0xFF111827)),
      ),
    );
  }

  Widget _buildAccountButton() {
    return InkWell(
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
        child: const Icon(LucideIcons.user, size: 18, color: Colors.white),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Main Scrollable Content Area
  // ---------------------------------------------------------------------------
  Widget _buildScrollableContent(BuildContext context, {required bool isDesktop}) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: isDesktop ? 24 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOverviewHeaderRow(),
          const SizedBox(height: 24),
          _buildKpiSection(context, isDesktop: isDesktop),
          const SizedBox(height: 24),
          _buildLowerSection(context, isDesktop: isDesktop),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Overview Header Row
  // ---------------------------------------------------------------------------
  Widget _buildOverviewHeaderRow() {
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
        _buildPeriodFilterButton(),
      ],
    );
  }

  Widget _buildPeriodFilterButton() {
    return InkWell(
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
            Obx(
              () => Text(
                controller.selectedPeriod.value,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF111827),
                ),
              ),
            ),
            const SizedBox(width: 24),
            const Icon(LucideIcons.chevronDown, size: 14, color: Color(0xFF111827)),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // KPI Section Helper Methods
  // ---------------------------------------------------------------------------
  Widget _buildKpiSection(BuildContext context, {required bool isDesktop}) {
    final kpiCards = DashboardController.kpiMetrics.map(_buildKpiCard).toList();

    if (isDesktop) {
      return Row(
        children: [
          Expanded(child: kpiCards[0]),
          const SizedBox(width: 16),
          Expanded(child: kpiCards[1]),
          const SizedBox(width: 16),
          Expanded(child: kpiCards[2]),
          const SizedBox(width: 16),
          Expanded(child: kpiCards[3]),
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
                  Expanded(child: kpiCards[0]),
                  const SizedBox(width: 16),
                  Expanded(child: kpiCards[1]),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: kpiCards[2]),
                  const SizedBox(width: 16),
                  Expanded(child: kpiCards[3]),
                ],
              ),
            ],
          );
        }

        return Column(
          children: [
            kpiCards[0],
            const SizedBox(height: 16),
            kpiCards[1],
            const SizedBox(height: 16),
            kpiCards[2],
            const SizedBox(height: 16),
            kpiCards[3],
          ],
        );
      },
    );
  }

  Widget _buildKpiCard(KpiMetricItem item) {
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
          _buildKpiCardTop(item),
          const SizedBox(height: 28),
          Text(
            item.title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF5B6070),
            ),
          ),
          const SizedBox(height: 4),
          _buildKpiCardValue(item),
        ],
      ),
    );
  }

  Widget _buildKpiCardTop(KpiMetricItem item) {
    return Row(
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
          child: Icon(item.icon, size: 18, color: const Color(0xFF111827)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: item.badgeBg,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            item.badgeText,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: item.badgeFg,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCardValue(KpiMetricItem item) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            item.mainValue,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: const Color(0xFF111827),
            ),
          ),
          if (item.subValue != null)
            Text(
              item.subValue!,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF5B6070),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Lower Row: Summary Table + Status Chart
  // ---------------------------------------------------------------------------
  Widget _buildLowerSection(BuildContext context, {required bool isDesktop}) {
    if (isDesktop) {
      return const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 6, child: _SubscriptionSummaryCard(isDesktop: true)),
          SizedBox(width: 16),
          Expanded(flex: 5, child: _SubscriptionStatusChartCard()),
        ],
      );
    }

    return const Column(
      children: [
        _SubscriptionSummaryCard(isDesktop: false),
        SizedBox(height: 16),
        _SubscriptionStatusChartCard(),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Component: Subscription Summary Card
// -----------------------------------------------------------------------------
class _SubscriptionSummaryCard extends StatelessWidget {
  final bool isDesktop;
  const _SubscriptionSummaryCard({this.isDesktop = true});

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
          _buildHeader(),
          const SizedBox(height: 12),
          if (isDesktop)
            _buildTableContent()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: 440, child: _buildTableContent()),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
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
        _buildPlanDropdown(),
      ],
    );
  }

  Widget _buildPlanDropdown() {
    return InkWell(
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
            const Icon(LucideIcons.chevronDown, size: 14, color: Color(0xFF111827)),
          ],
        ),
      ),
    );
  }

  Widget _buildTableContent() {
    return Column(
      children: [
        _buildTableHeader(),
        _buildTableRows(),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9EAEE), width: 1.0),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: Text(
              'Customer',
              style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF5B6070)),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              'Renewal Date',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF5B6070)),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              'Status',
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF5B6070)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRows() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: DashboardController.subscriptionRows.length,
      itemBuilder: (context, index) {
        final row = DashboardController.subscriptionRows[index];
        return _buildTableRowItem(row);
      },
    );
  }

  Widget _buildTableRowItem(SubscriptionRow row) {
    return InkWell(
      onTap: () {},
      hoverColor: const Color(0xFFF8F9FA),
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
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
            Expanded(
              flex: 5,
              child: Text(
                row.date,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF111827)),
              ),
            ),
            Expanded(
              flex: 5,
              child: Align(
                alignment: Alignment.centerRight,
                child: _buildStatusBadge(row),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(SubscriptionRow row) {
    return Container(
      constraints: const BoxConstraints(minWidth: 62),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
    );
  }
}

// -----------------------------------------------------------------------------
// Component: Subscription Status Chart Card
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
          _buildHeader(),
          const SizedBox(height: 16),
          _buildChartBody(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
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
        _buildStatusDropdown(),
      ],
    );
  }

  Widget _buildStatusDropdown() {
    return InkWell(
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
            const Icon(LucideIcons.chevronDown, size: 14, color: Color(0xFF111827)),
          ],
        ),
      ),
    );
  }

  Widget _buildChartBody() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildYAxis(),
        const SizedBox(width: 12),
        Expanded(child: _buildBarsAndLabels()),
      ],
    );
  }

  Widget _buildYAxis() {
    return SizedBox(
      height: 288,
      width: 28,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: DashboardController.chartYAxisLabels
            .map((label) => _YAxisLabel(label))
            .toList(),
      ),
    );
  }

  Widget _buildBarsAndLabels() {
    return Column(
      children: [
        _buildBarColumns(),
        const SizedBox(height: 12),
        _buildBarLabels(),
      ],
    );
  }

  Widget _buildBarColumns() {
    return SizedBox(
      height: 288,
      child: Row(
        children: DashboardController.statusBars
            .map((bar) => Expanded(child: _buildBarTrack(bar)))
            .toList(),
      ),
    );
  }

  Widget _buildBarTrack(StatusBarItem bar) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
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
    );
  }

  Widget _buildBarLabels() {
    return Row(
      children: DashboardController.statusBars.map((bar) {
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
