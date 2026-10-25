import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lucide_icons/lucide_icons.dart';

export 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Centralized icon definitions for the Subsyra portal.
///
/// Follows project guidelines: all icons referenced across UI features must be
/// declared here to maintain visual consistency and easy customization.
abstract final class AppIcons {
  // Input Fields & Authentication (Modern Lined / Outline Icons)
  static const IconData email = LucideIcons.mail;
  static const IconData lock = LucideIcons.lock;
  static const IconData eye = LucideIcons.eye;
  static const IconData eyeOff = LucideIcons.eyeOff;
  static const IconData eyeSlash = LucideIcons.eyeOff;
  static const IconData user = LucideIcons.user;
  static const IconData phone = LucideIcons.phone;
  static const IconData key = LucideIcons.key;
  static const IconData fieldSearch = LucideIcons.search;
  static const IconData fieldSuccess = LucideIcons.checkCircle2;
  static const IconData fieldError = LucideIcons.alertCircle;

  // FontAwesome Alternatives (if specifically needed)
  static const FaIconData faEmail = FontAwesomeIcons.envelope;
  static const FaIconData faLock = FontAwesomeIcons.lock;
  static const FaIconData faEye = FontAwesomeIcons.eye;
  static const FaIconData faEyeSlash = FontAwesomeIcons.eyeSlash;
  static const FaIconData faUser = FontAwesomeIcons.user;
  static const FaIconData faPhone = FontAwesomeIcons.phone;
  static const FaIconData faKey = FontAwesomeIcons.key;

  // Navigation / Sidebar (Subsyra Subscription & Billing Suite)
  static const IconData dashboard = LucideIcons.layoutDashboard;
  static const IconData subscriptions = LucideIcons.repeat;
  static const IconData plans = LucideIcons.layers;
  static const IconData customers = LucideIcons.users;
  static const IconData invoices = LucideIcons.fileText;
  static const IconData payments = LucideIcons.creditCard;
  static const IconData analytics = LucideIcons.barChart2;
  static const IconData settings = LucideIcons.sliders;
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
