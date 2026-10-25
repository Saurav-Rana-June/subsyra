import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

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
/// - Active nav item styled with theme primary color and high-contrast typography
/// - Inactive items styled with onSurface typography and theme hover state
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
    final theme = Theme.of(context);
    final effectiveItems = items ?? defaultItems;
    final activeRoute = currentRoute ?? Routes.dashboard;
    final bg = backgroundColor ?? theme.colorScheme.surface;
    final currentWidth = isCollapsed ? collapsedWidth : expandedWidth;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeInOutCubic,
      width: currentWidth,
      height: double.infinity,
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outline, width: 1.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header / Logo Section (80px high, border bottom)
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
    final theme = Theme.of(context);

    return Container(
      height: 80,
      padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 12 : 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline, width: 1.0),
        ),
      ),
      child: isCollapsed
          ? Center(
              child: Tooltip(
                message: 'Expand Sidebar',
                child: InkWell(
                  onTap: onToggleCollapse,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.input),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: theme.colorScheme.onSurface,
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
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.input),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.chevronLeft,
                        size: 16,
                        color: theme.colorScheme.onSurface,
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final content = InkWell(
      onTap: () => onItemSelected?.call(item),
      borderRadius: BorderRadius.circular(AppRadius.input),
      hoverColor: isSelected
          ? theme.colorScheme.primary
          : (isDark ? AppColors.hoverDark : AppColors.hoverLight),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 44,
        padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 0 : 16),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.input),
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
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
            ),

            if (!isCollapsed) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.r14.copyWith(
                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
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
                        ? theme.colorScheme.secondary
                        : theme.colorScheme.outline,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Text(
                    item.badge!,
                    style: AppTypography.r10.copyWith(
                      color: isSelected
                          ? theme.colorScheme.onSecondary
                          : AppColors.textSecondaryLight,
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
        color: AppColors.primaryCharcoal,
        borderRadius: BorderRadius.circular(AppRadius.chip - 2),
      ),
      textStyle: AppTypography.r12.copyWith(
        color: Colors.white,
      ),
      child: content,
    );
  }

  Widget _buildFooter(BuildContext context) {
    if (footer != null) return footer!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      child: isCollapsed
          ? Tooltip(
              message: 'Support',
              child: InkWell(
                onTap: onSupportPressed,
                borderRadius: BorderRadius.circular(AppRadius.input),
                child: Container(
                  width: double.infinity,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    LucideIcons.lifeBuoy,
                    size: 16,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            )
          : InkWell(
              onTap: onSupportPressed,
              borderRadius: BorderRadius.circular(AppRadius.input),
              hoverColor: isDark ? AppColors.hoverDark : AppColors.hoverLight,
              child: Container(
                width: double.infinity,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      LucideIcons.lifeBuoy,
                      size: 16,
                      color: theme.colorScheme.onSurface,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Support',
                      style: AppTypography.r13.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
