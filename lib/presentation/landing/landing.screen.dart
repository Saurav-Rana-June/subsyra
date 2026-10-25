import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/presentation/dashboard/dashboard.screen.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Landing App Shell Screen for Subsyra.
///
/// Houses the master layout:
/// - Collapsible navigation sidebar (and mobile drawer)
/// - Topbar with dynamic title, search, notifications, and profile action
/// - Changeable content area hosting Dashboard, Subscriptions, Customers,
///   Invoices, Payments, Analytics, and Settings modules.
class LandingScreen extends GetView<LandingController> {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: isDesktop ? null : _buildDrawer(context),
      body: SafeArea(
        child: Builder(
          builder: (scaffoldContext) => _buildBody(scaffoldContext, isDesktop: isDesktop),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Master Shell Layout Builders
  // ---------------------------------------------------------------------------
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Obx(
        () => CustomSidebar(
          isCollapsed: false,
          currentRoute: controller.currentRoute.value,
          onSupportPressed: controller.onSupportPressed,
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
        Expanded(
          child: _buildMainColumn(context, isDesktop: isDesktop),
        ),
      ],
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Obx(
      () => CustomSidebar(
        isCollapsed: controller.isSidebarCollapsed.value,
        onToggleCollapse: controller.toggleSidebar,
        currentRoute: controller.currentRoute.value,
        onSupportPressed: controller.onSupportPressed,
        onItemSelected: (item) => controller.onNavigate(item.route),
      ),
    );
  }

  Widget _buildMainColumn(BuildContext context, {required bool isDesktop}) {
    return Column(
      children: [
        _buildTopbar(context, isDesktop: isDesktop),
        Expanded(
          child: _buildChangeableContent(context, isDesktop: isDesktop),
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
            child: Obx(
              () => Text(
                controller.currentTitle,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: isDesktop ? 26 : 22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  color: const Color(0xFF111827),
                ),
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
              onChanged: (val) => controller.searchQuery.value = val,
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
  // Changeable Content Slot (Dashboard, Subscriptions, Customers, Invoices, etc.)
  // ---------------------------------------------------------------------------
  Widget _buildChangeableContent(BuildContext context, {required bool isDesktop}) {
    return Obx(() {
      final route = controller.currentRoute.value;
      switch (route) {
        case Routes.subscriptions:
          return _buildModulePlaceholder(
            title: 'Subscriptions',
            icon: LucideIcons.repeat,
            description:
                'Manage recurring subscriber plans, renewal intervals, pauses, and cancellations.',
            isDesktop: isDesktop,
          );
        case Routes.plans:
          return _buildModulePlaceholder(
            title: 'Plans & Pricing',
            icon: LucideIcons.layers,
            description:
                'Configure billing tiers, trial periods, feature flags, and custom enterprise pricing.',
            isDesktop: isDesktop,
          );
        case Routes.customers:
          return _buildModulePlaceholder(
            title: 'Customers',
            icon: LucideIcons.users,
            description:
                'View subscriber profiles, payment histories, active cards, and customer lifecycles.',
            isDesktop: isDesktop,
          );
        case Routes.invoices:
          return _buildModulePlaceholder(
            title: 'Invoices',
            icon: LucideIcons.fileText,
            description:
                'Track issued invoices, tax breakdown receipts, overdue notices, and automated reminders.',
            isDesktop: isDesktop,
          );
        case Routes.payments:
          return _buildModulePlaceholder(
            title: 'Payments',
            icon: LucideIcons.creditCard,
            description:
                'Audit payment gateway transactions, settlements, chargebacks, and refund records.',
            isDesktop: isDesktop,
          );
        case Routes.analytics:
          return _buildModulePlaceholder(
            title: 'Analytics',
            icon: LucideIcons.trendingUp,
            description:
                'Monitor MRR / ARR growth, cohort retention curves, churn analytics, and forecasts.',
            isDesktop: isDesktop,
          );
        case Routes.settings:
          return _buildModulePlaceholder(
            title: 'Settings',
            icon: LucideIcons.sliders,
            description:
                'Configure billing preferences, payment gateways, tax rules, webhooks, and team access.',
            isDesktop: isDesktop,
          );
        case Routes.dashboard:
        default:
          return const DashboardScreen();
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Module Placeholder View (for routes awaiting dedicated feature views)
  // ---------------------------------------------------------------------------
  Widget _buildModulePlaceholder({
    required String title,
    required IconData icon,
    required String description,
    required bool isDesktop,
  }) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: isDesktop ? 24 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isDesktop ? 36 : 24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE9EAEE)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 26, color: const Color(0xFF111827)),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF5B6070),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
