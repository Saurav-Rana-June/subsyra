import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';
import 'package:subsyra/data/extensions/spacing.extension.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Model representing an individual sidebar destination.
class SidebarItem {
  final String title;
  final IconData icon;
  final String route;
  final String? badge;

  const SidebarItem({
    required this.title,
    required this.icon,
    required this.route,
    this.badge,
  });
}

/// A modern, responsive collapsible sidebar navigation component for Subsyra.
///
/// Features:
/// - Subsyra Billing & Subscription suite options by default:
///   (Dashboard, Subscriptions, Plans, Customers, Invoices, Payments, Analytics, Settings)
/// - Smooth expand/collapse animation with collapsible toggle
/// - Active navigation indicator with Subsyra brand orange accent
/// - Compact icon-only view with tooltips on hover
/// - Responsive support for Desktop, Tablet, and Mobile drawer
class CustomSidebar extends StatelessWidget {
  const CustomSidebar({
    super.key,
    this.items,
    this.isCollapsed = false,
    this.onToggleCollapse,
    this.currentRoute,
    this.onItemSelected,
    this.header,
    this.footer,
    this.backgroundColor,
    this.collapsedWidth = 74.0,
    this.expandedWidth = 250.0,
  });

  /// The navigation destinations rendered in the sidebar.
  final List<SidebarItem>? items;

  /// Whether the sidebar is rendered in compact icon-only mode.
  final bool isCollapsed;

  /// Callback when collapse toggle button is pressed.
  final VoidCallback? onToggleCollapse;

  /// The active route path (e.g. `Routes.dashboard`).
  final String? currentRoute;

  /// Callback when an item is selected.
  final ValueChanged<SidebarItem>? onItemSelected;

  /// Optional header widget overriding default logo.
  final Widget? header;

  /// Optional footer widget overriding default profile/collapse controls.
  final Widget? footer;

  /// Sidebar background color.
  final Color? backgroundColor;

  /// Width when collapsed (default: 74.0).
  final double collapsedWidth;

  /// Width when expanded (default: 250.0).
  final double expandedWidth;

  /// Default Subsyra Subscription & Billing Navigation Suite
  static const List<SidebarItem> defaultItems = [
    SidebarItem(
      title: 'Dashboard',
      icon: AppIcons.dashboard,
      route: Routes.dashboard,
    ),
    SidebarItem(
      title: 'Subscriptions',
      icon: AppIcons.subscriptions,
      route: Routes.subscriptions,
    ),
    SidebarItem(
      title: 'Plans',
      icon: AppIcons.plans,
      route: Routes.plans,
    ),
    SidebarItem(
      title: 'Customers',
      icon: AppIcons.customers,
      route: Routes.customers,
    ),
    SidebarItem(
      title: 'Invoices',
      icon: AppIcons.invoices,
      route: Routes.invoices,
    ),
    SidebarItem(
      title: 'Payments',
      icon: AppIcons.payments,
      route: Routes.payments,
    ),
    SidebarItem(
      title: 'Analytics',
      icon: AppIcons.analytics,
      route: Routes.analytics,
    ),
    SidebarItem(
      title: 'Settings',
      icon: AppIcons.settings,
      route: Routes.settings,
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
          right: BorderSide(
            color: Color(0xFFE5E7EB),
            width: 1.0,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header / Logo Section
          _buildHeader(context),

          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFF3F4F6),
          ),
          Spacing.s12.h,

          // Navigation Links
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              itemCount: effectiveItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final item = effectiveItems[index];
                final isSelected = item.route == activeRoute;
                return _buildNavItem(context, item, isSelected);
              },
            ),
          ),

          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFF3F4F6),
          ),

          // Footer / Collapse Toggle Section
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    if (header != null) return header!;

    return Container(
      height: 70,
      padding: EdgeInsets.symmetric(
        horizontal: isCollapsed ? 14 : 20,
      ),
      alignment: Alignment.centerLeft,
      child: isCollapsed
          ? Center(
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accentOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  'S',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          : Row(
              children: [
                SvgPicture.asset(
                  'assets/logos/subsyra_full_ logo.svg',
                  height: 32,
                  fit: BoxFit.contain,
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
      borderRadius: BorderRadius.circular(10),
      hoverColor: const Color(0xFFFFF7ED),
      splashColor: const Color(0xFFFFEDD5),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 44,
        padding: EdgeInsets.symmetric(
          horizontal: isCollapsed ? 0 : 14,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF7ED) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isSelected
              ? Border.all(color: const Color(0xFFFFD8A8), width: 1)
              : null,
        ),
        child: Row(
          mainAxisAlignment:
              isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            // Icon
            Icon(
              item.icon,
              size: 20,
              color: isSelected
                  ? const Color(0xFFFA8C16)
                  : const Color(0xFF6B7280),
            ),

            if (!isCollapsed) ...[
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFFFA8C16)
                        : const Color(0xFF374151),
                  ),
                ),
              ),
              if (item.badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
                      color: isSelected ? Colors.white : const Color(0xFF4B5563),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );

    if (isCollapsed) {
      return Tooltip(
        message: item.title,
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

    return content;
  }

  Widget _buildFooter(BuildContext context) {
    if (footer != null) return footer!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: isCollapsed
          ? Center(
              child: IconButton(
                tooltip: 'Expand Sidebar',
                onPressed: onToggleCollapse,
                icon: const Icon(
                  AppIcons.expandSidebar,
                  size: 20,
                  color: Color(0xFF6B7280),
                ),
              ),
            )
          : Row(
              children: [
                // Quick User avatar and info
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFFE5E7EB),
                        child: Text(
                          'AD',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF374151),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Admin User',
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF111827),
                              ),
                            ),
                            Text(
                              'admin@subsyra.com',
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Collapse Toggle Button
                IconButton(
                  tooltip: 'Collapse Sidebar',
                  onPressed: onToggleCollapse,
                  icon: const Icon(
                    AppIcons.collapseSidebar,
                    size: 18,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
    );
  }
}
