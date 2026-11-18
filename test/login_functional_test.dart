import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scenario_kit_flutter/testing.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/presentation/login/controllers/login.controller.dart';
import 'package:subsyra/presentation/login/login.screen.dart';
import 'package:subsyra/testing/app_tests.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    Get.reset();
    Get.put(GlobalController(), permanent: true);
    Get.put<LoginController>(LoginController());
    registerAppFunctionalTests();
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> pumpLoginApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;

    final controller = Get.find<LoginController>();
    controller.emailController.clear();
    controller.passwordController.clear();
    controller.showEmailSuggestions.value = false;
    controller.errorMessage.value = null;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(1440, 1024),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => const GetMaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Execute single functional test on Login Screen', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final suite = ScenarioTestRegistry.instance.findSuite('Login Screen')!;
    final test = suite.tests.first;

    final result = await ScenarioTestHarness.runTest(
      tester,
      test,
      pumpApp: () => pumpLoginApp(tester),
    );

    // Expressive matchers
    expect(result, isTestPassed);
    expect(result, hasPassedSteps(test.steps.length));
  });

  testWidgets('Execute complete Login Screen test suite & export reports', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final suite = ScenarioTestRegistry.instance.findSuite('Login Screen')!;
    
    // Pump app once initially
    await pumpLoginApp(tester);

    final summary = await ScenarioTestHarness.runSuite(
      tester,
      suite,
      pumpApp: () async {
        // ignore: avoid_print
        print('--- pumpApp callback triggered ---');
        final controller = Get.find<LoginController>();
        controller.emailController.clear();
        controller.passwordController.clear();
        controller.showEmailSuggestions.value = false;
        controller.errorMessage.value = null;
        await tester.pump();
      },
      stopOnFirstFailure: false,
    );
    // ignore: avoid_print
    expect(summary, isExecutionSuccess);
    expect(summary, hasPassCount(suite.tests.length));
    expect(summary, hasFailCount(0));

    // Generate and export HTML & JSON reports
    final report = ScenarioTestHarness.generateReport(
      summaries: [summary],
      title: 'Login Screen Automated Functional Test Run',
      environment: {
        'os': Platform.operatingSystem,
        'suite': 'Login Screen',
        'framework': 'Flutter',
      },
    );

    final reportsDir = Directory('build/reports');
    if (!reportsDir.existsSync()) {
      reportsDir.createSync(recursive: true);
    }

    final html = const HtmlReportExporter().export(report);
    File('build/reports/login_functional_report.html').writeAsStringSync(html);

    final json = const JsonReportExporter().export(report);
    File('build/reports/login_functional_report.json').writeAsStringSync(json);

    expect(File('build/reports/login_functional_report.html').existsSync(), isTrue);
    expect(File('build/reports/login_functional_report.json').existsSync(), isTrue);

    // Clear widget tree and focus to ensure clean teardown
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
