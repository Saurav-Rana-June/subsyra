import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';

/// Model representing an individual sidebar destination.
class SidebarItem {
  final String title;
  final IconData icon;
  final String route;
  final String? badge;
  final String? tooltip;

  const SidebarItem({
    required this.title,
    required this.icon,
    required this.route,
    this.badge,
    this.tooltip,
  });
}

/// A modern, responsive collapsible sidebar navigation component for Subsyra.
///
/// Implements pixel-perfect design matching Subsyra's dashboard specification:
/// - Subsyra Billing & Subscription suite options
/// - 80px header with Subsyra logo and 36x36 rounded collapse toggle button
/// - Active nav item with solid `#0a0a0a` background and white typography
/// - Inactive items with `#111827` typography and `#f8f9fa` hover state
/// - 44px rounded Support action button at the bottom
class CustomSidebar extends StatelessWidget {
  const CustomSidebar({
    super.key,
    this.items,
    this.isCollapsed = false,
    this.onToggleCollapse,
    this.onSupportPressed,
    this.currentRoute,
    this.onItemSelected,
    this.header,
    this.footer,
    this.backgroundColor,
    this.collapsedWidth = 74.0,
    this.expandedWidth = 240.0,
  });

  /// The navigation destinations rendered in the sidebar.
  final List<SidebarItem>? items;

  /// Whether the sidebar is rendered in compact icon-only mode.
  final bool isCollapsed;

  /// Callback when collapse toggle button is pressed.
  final VoidCallback? onToggleCollapse;

  /// Callback when support button is pressed.
  final VoidCallback? onSupportPressed;

  /// The active route path (e.g. `Routes.dashboard`).
  final String? currentRoute;

  /// Callback when an item is selected.
  final ValueChanged<SidebarItem>? onItemSelected;

  /// Optional header widget overriding default logo and collapse button.
  final Widget? header;

  /// Optional footer widget overriding default support button.
  final Widget? footer;

  /// Sidebar background color.
  final Color? backgroundColor;

  /// Width when collapsed (default: 74.0).
  final double collapsedWidth;

  /// Width when expanded (default: 240.0).
  final double expandedWidth;

  /// Default Subsyra Subscription & Billing Navigation Suite
  static const List<SidebarItem> defaultItems = [
    SidebarItem(
      title: 'Dashboard',
      icon: LucideIcons.layoutGrid,
      route: Routes.dashboard,
      tooltip: 'Performance overview, KPI metrics & charts',
    ),
    SidebarItem(
      title: 'Subscriptions',
      icon: LucideIcons.refreshCw,
      route: Routes.subscriptions,
      tooltip: 'Active, renewing, paused & cancelled subscriptions',
    ),
    SidebarItem(
      title: 'Plans',
      icon: LucideIcons.layers,
      route: Routes.plans,
      tooltip: 'Plan tiers, pricing models & feature entitlements',
    ),
    SidebarItem(
      title: 'Customers',
      icon: LucideIcons.users,
      route: Routes.customers,
      tooltip: 'Subscriber profiles, payment methods & history',
    ),
    SidebarItem(
      title: 'Invoices',
      icon: LucideIcons.fileText,
      route: Routes.invoices,
      tooltip: 'Issued invoices, tax receipts & overdue items',
    ),
    SidebarItem(
      title: 'Payments',
      icon: LucideIcons.creditCard,
      route: Routes.payments,
      tooltip: 'Gateway transactions, settlements & refunds',
    ),
    SidebarItem(
      title: 'Analytics',
      icon: LucideIcons.trendingUp,
      route: Routes.analytics,
      tooltip: 'MRR / ARR tracking, churn rates & forecasts',
    ),
    SidebarItem(
      title: 'Settings',
      icon: LucideIcons.sliders,
      route: Routes.settings,
      tooltip: 'Billing configurations, tax rules & team access',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final effectiveItems = items ?? defaultItems;
    final activeRoute = currentRoute ?? Routes.dashboard;
    final bg = backgroundColor ?? Colors.white;
    final currentWidth = isCollapsed ? collapsedWidth : expandedWidth;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeInOutCubic,
      width: currentWidth,
      height: double.infinity,
      decoration: BoxDecoration(
        color: bg,
        border: const Border(
          right: BorderSide(color: Color(0xFFE9EAEE), width: 1.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header / Logo Section (80px high, border bottom #e9eaee)
          _buildHeader(context),

          // Navigation Links (padding: 24px 16px 16px, gap: 8px)
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: isCollapsed ? 12 : 16,
                vertical: 24,
              ),
              itemCount: effectiveItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = effectiveItems[index];
                final isSelected = item.route == activeRoute;
                return _buildNavItem(context, item, isSelected);
              },
            ),
          ),

          // Footer / Support Section
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    if (header != null) return header!;

    return Container(
      height: 80,
      padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 12 : 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9EAEE), width: 1.0),
        ),
      ),
      child: isCollapsed
          ? Center(
              child: Tooltip(
                message: 'Expand Sidebar',
                child: InkWell(
                  onTap: onToggleCollapse,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Subsyra Brand Logo
                Flexible(
                  child: Image.asset(
                    'assets/logos/subsyra_full_logo_light.png',
                    height: 38,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        SvgPicture.asset(
                          'assets/logos/subsyra_full_ logo.svg',
                          height: 38,
                          fit: BoxFit.contain,
                        ),
                  ),
                ),

                // Collapse Button
                Tooltip(
                  message: 'Collapse Sidebar',
                  child: InkWell(
                    onTap: onToggleCollapse,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        LucideIcons.chevronLeft,
                        size: 16,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    SidebarItem item,
    bool isSelected,
  ) {
    final content = InkWell(
      onTap: () => onItemSelected?.call(item),
      borderRadius: BorderRadius.circular(12),
      hoverColor: isSelected
          ? const Color(0xFF0A0A0A)
          : const Color(0xFFF8F9FA),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 44,
        padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 0 : 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0A0A0A) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: isCollapsed
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            // Icon
            Icon(
              item.icon,
              size: 16,
              color: isSelected ? Colors.white : const Color(0xFF111827),
            ),

            if (!isCollapsed) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                    color: isSelected ? Colors.white : const Color(0xFF111827),
                  ),
                ),
              ),
              if (item.badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFA8C16)
                        : const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.badge!,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF4B5563),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );

    return Tooltip(
      message: item.tooltip ?? item.title,
      preferBelow: false,
      verticalOffset: 20,
      decoration: BoxDecoration(
        color: const Color(0xFF1F2937),
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
      child: content,
    );
  }

  Widget _buildFooter(BuildContext context) {
    if (footer != null) return footer!;

    return Container(
      padding: const EdgeInsets.all(16),
      child: isCollapsed
          ? Tooltip(
              message: 'Support',
              child: InkWell(
                onTap: onSupportPressed,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.lifeBuoy,
                    size: 16,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
            )
          : InkWell(
              onTap: onSupportPressed,
              borderRadius: BorderRadius.circular(12),
              hoverColor: const Color(0xFFECEEF1),
              child: Container(
                width: double.infinity,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      LucideIcons.lifeBuoy,
                      size: 16,
                      color: Color(0xFF111827),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Support',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
