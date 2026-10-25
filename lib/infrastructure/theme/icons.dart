import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Centralized icon definitions for the Subsyra portal.
///
/// Follows project guidelines: all icons referenced across UI features must be
/// declared here to maintain visual consistency and easy customization.
abstract final class AppIcons {
  // Navigation / Sidebar
  static const IconData dashboard = LucideIcons.layoutDashboard;
  static const IconData projects = LucideIcons.briefcase;
  static const IconData timeLog = LucideIcons.clock;
  static const IconData resources = LucideIcons.layers;
  static const IconData users = LucideIcons.users;
  static const IconData projectTemplates = LucideIcons.layoutTemplate;
  static const IconData menuSettings = LucideIcons.sliders;
  static const IconData support = LucideIcons.helpCircle;
  static const IconData collapseSidebar = LucideIcons.chevronLeft;
  static const IconData expandSidebar = LucideIcons.chevronRight;

  // Header & Controls
  static const IconData search = LucideIcons.search;
  static const IconData notifications = LucideIcons.bell;
  static const IconData userProfile = LucideIcons.user;
  static const IconData chevronDown = LucideIcons.chevronDown;
  static const IconData chevronUp = LucideIcons.chevronUp;
  static const IconData filter = LucideIcons.filter;
  static const IconData calendar = LucideIcons.calendar;

  // Metric & Stat Badges
  static const IconData trendUp = LucideIcons.arrowUpRight;
  static const IconData trendDown = LucideIcons.arrowDownRight;
  static const IconData revenue = LucideIcons.barChart2;
  static const IconData checkCircle = LucideIcons.checkCircle2;
  static const IconData alertCircle = LucideIcons.alertCircle;
  static const IconData clockPending = LucideIcons.clock;

  // Actions
  static const IconData add = LucideIcons.plus;
  static const IconData edit = LucideIcons.pencil;
  static const IconData delete = LucideIcons.trash2;
  static const IconData download = LucideIcons.download;
  static const IconData upload = LucideIcons.upload;
  static const IconData refresh = LucideIcons.refreshCw;
  static const IconData logout = LucideIcons.logOut;
}
