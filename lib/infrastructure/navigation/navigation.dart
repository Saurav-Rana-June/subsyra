import 'package:get/get.dart';
import 'package:subsyra/infrastructure/navigation/bindings/controllers/controllers_bindings.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/presentation/screens.dart';

/// Centralized router table mapping routes to screen widgets and controller bindings.
abstract final class Nav {
  static List<GetPage> routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashScreen(),
      binding: SplashControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginScreen(),
      binding: LoginControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.landing,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.dashboard,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.subscriptions,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.plans,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.customers,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.invoices,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.payments,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.analytics,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.settings,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.profile,
      page: () => const LandingScreen(),
      binding: LandingControllerBinding(),
      transition: Transition.fadeIn,
    ),
  ];
}
