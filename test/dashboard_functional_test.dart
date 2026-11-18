import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scenario_kit_flutter/testing.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/dashboard/dashboard.screen.dart';
import 'package:subsyra/testing/app_tests.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    Get.reset();
    Get.put(GlobalController(), permanent: true);
    Get.put<DashboardController>(DashboardController());
    registerAppFunctionalTests();
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> pumpDashboardApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;

    final controller = Get.find<DashboardController>();
    controller.selectedPeriod.value = 'Last 30 Days';
    controller.selectedPlanFilter.value = 'Plan';
    controller.selectedStatusFilter.value = 'All';

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(1440, 1024),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => const GetMaterialApp(
          home: Scaffold(
            body: DashboardScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Execute single functional test on Dashboard Screen', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final suite = ScenarioTestRegistry.instance.findSuite('Dashboard Screen')!;
    final test = suite.tests.first;

    final result = await ScenarioTestHarness.runTest(
      tester,
      test,
      pumpApp: () => pumpDashboardApp(tester),
    );

    // Expressive matchers
    expect(result, isTestPassed);
    expect(result, hasPassedSteps(test.steps.length));
  });

  testWidgets('Execute complete Dashboard Screen test suite & export reports', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final suite = ScenarioTestRegistry.instance.findSuite('Dashboard Screen')!;

    // Pump app once initially
    await pumpDashboardApp(tester);

    final summary = await ScenarioTestHarness.runSuite(
      tester,
      suite,
      pumpApp: () async {
        final controller = Get.find<DashboardController>();
        controller.selectedPeriod.value = 'Last 30 Days';
        controller.selectedPlanFilter.value = 'Plan';
        controller.selectedStatusFilter.value = 'All';
        await tester.pump();
      },
      stopOnFirstFailure: false,
    );

    expect(summary, isExecutionSuccess);
    expect(summary, hasPassCount(suite.tests.length));
    expect(summary, hasFailCount(0));

    // Generate and export HTML & JSON reports
    final report = ScenarioTestHarness.generateReport(
      summaries: [summary],
      title: 'Dashboard Screen Automated Functional Test Run',
      environment: {
        'os': Platform.operatingSystem,
        'suite': 'Dashboard Screen',
        'framework': 'Flutter',
      },
    );

    final reportsDir = Directory('build/reports');
    if (!reportsDir.existsSync()) {
      reportsDir.createSync(recursive: true);
    }

    final html = const HtmlReportExporter().export(report);
    File('build/reports/dashboard_functional_report.html').writeAsStringSync(html);

    final json = const JsonReportExporter().export(report);
    File('build/reports/dashboard_functional_report.json').writeAsStringSync(json);

    expect(File('build/reports/dashboard_functional_report.html').existsSync(), isTrue);
    expect(File('build/reports/dashboard_functional_report.json').existsSync(), isTrue);

    // Clear widget tree and focus to ensure clean teardown
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
