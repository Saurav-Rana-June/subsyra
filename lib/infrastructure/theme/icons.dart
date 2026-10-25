import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lucide_icons/lucide_icons.dart';

export 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Centralized icon definitions for the Subsyra portal.
///
/// Follows project guidelines: all icons referenced across UI features must be
/// declared here to maintain visual consistency and easy customization.
abstract final class AppIcons {
  // Input Fields & Authentication (FontAwesome Icons)
  static const FaIconData email = FontAwesomeIcons.envelope;
  static const FaIconData lock = FontAwesomeIcons.lock;
  static const FaIconData eye = FontAwesomeIcons.eye;
  static const FaIconData eyeSlash = FontAwesomeIcons.eyeSlash;
  static const FaIconData user = FontAwesomeIcons.user;
  static const FaIconData phone = FontAwesomeIcons.phone;
  static const FaIconData key = FontAwesomeIcons.key;
  static const FaIconData fieldSearch = FontAwesomeIcons.magnifyingGlass;
  static const FaIconData fieldSuccess = FontAwesomeIcons.circleCheck;
  static const FaIconData fieldError = FontAwesomeIcons.circleExclamation;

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
