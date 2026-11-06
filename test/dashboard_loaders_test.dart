import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/dashboard/dashboard.screen.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('Dashboard Loaders Component Tests', () {
    testWidgets('CustomCustomerHeroLoader renders properly on desktop and mobile', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CustomCustomerHeroLoader(isDesktop: true),
                CustomCustomerHeroLoader(isDesktop: false),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomCustomerHeroLoader), findsNWidgets(2));
      expect(find.byType(CustomShimmer), findsNWidgets(2));
    });

    testWidgets('CustomKpiCardLoader renders individual card and responsive section', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const CustomKpiCardLoader(),
                CustomKpiCardLoader.section(isDesktop: true, count: 4),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomKpiCardLoader), findsNWidgets(5));
    });

    testWidgets('CustomSubscriptionSummaryLoader renders desktop and scrollable mobile views', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CustomSubscriptionSummaryLoader(isDesktop: true, rowCount: 5),
                CustomSubscriptionSummaryLoader(isDesktop: false, rowCount: 3),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomSubscriptionSummaryLoader), findsNWidgets(2));
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });

    testWidgets('CustomStatusChartLoader renders header and vertical bar columns', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomStatusChartLoader(barCount: 4),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomStatusChartLoader), findsOneWidget);
    });

    testWidgets('DashboardScreen renders all loader widgets when isLoading is true', (tester) async {
      currentRole = UserRole.customer;
      final controller = Get.put<DashboardController>(DashboardController());
      Get.put<GlobalController>(GlobalController());
      controller.isLoading.value = true;

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: DashboardScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CustomCustomerHeroLoader), findsOneWidget);
      expect(find.byType(CustomKpiCardLoader), findsWidgets);
      expect(find.byType(CustomSubscriptionSummaryLoader), findsOneWidget);
      expect(find.byType(CustomStatusChartLoader), findsOneWidget);
    });
  });
}
