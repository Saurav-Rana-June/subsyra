import 'package:scenario_kit_flutter/scenario_kit_flutter.dart';

/// Registers functional test suites for in-app live testing and automated CI execution.
void registerAppFunctionalTests() {
  final registry = ScenarioTestRegistry.instance;

  if (registry.findSuite('Login Screen') == null) {
    _registerLoginTests(registry);
  }

  if (registry.findSuite('Dashboard Screen') == null) {
    _registerDashboardTests(registry);
  }
}

void _registerLoginTests(ScenarioTestRegistry registry) {
  registry.registerSuite(
    ScenarioTestSuite(
      screenName: 'Login Screen',
      tests: [
        // Test Case 1: UI Elements Smoke Check
        ScenarioTest(
          name: 'Verify Login UI Elements',
          group: 'Smoke',
          description:
              'Asserts email, password fields, submit button, and brand headers are rendered',
          screenshotPolicy: const ScreenshotPolicy(
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            AssertExistsStep(finder: StepFinder.byKeyString('email_input')),
            AssertExistsStep(finder: StepFinder.byKeyString('password_input')),
            AssertExistsStep(finder: StepFinder.byKeyString('login_button')),
            AssertExistsStep(finder: StepFinder.byText('Welcome back')),
            AssertExistsStep(finder: StepFinder.byText('Remember me')),
            AssertExistsStep(finder: StepFinder.byText('Forgot password?')),
          ],
        ),

        // Test Case 2: Validation Failure on Empty Submit
        ScenarioTest(
          name: 'Empty Form Validation',
          group: 'Validation',
          description:
              'Submits an empty form and verifies required field validation errors appear',
          screenshotPolicy: const ScreenshotPolicy(
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            ClearTextStep(finder: StepFinder.byKeyString('email_input')),
            ClearTextStep(finder: StepFinder.byKeyString('password_input')),
            TapStep(finder: StepFinder.byKeyString('login_button')),
            AssertExistsStep(
              finder: StepFinder.byText('Please enter your email'),
            ),
            AssertExistsStep(
              finder: StepFinder.byText('Please enter your password'),
            ),
          ],
        ),

        // Test Case 3: Invalid Email Validation
        ScenarioTest(
          name: 'Invalid Email Validation',
          group: 'Validation',
          description:
              'Submits malformed email and verifies email validation error appears',
          screenshotPolicy: const ScreenshotPolicy(
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            EnterTextStep(
              finder: StepFinder.byKeyString('email_input'),
              text: 'not-an-email',
            ),
            EnterTextStep(
              finder: StepFinder.byKeyString('password_input'),
              text: 'SubsyraSecure2026!',
            ),
            TapStep(finder: StepFinder.byKeyString('login_button')),
            AssertExistsStep(
              finder: StepFinder.byText('Please enter a valid email address'),
            ),
          ],
        ),

        // Test Case 4: Short Password Validation
        ScenarioTest(
          name: 'Short Password Validation',
          group: 'Validation',
          description:
              'Submits password under 6 characters and verifies character length error',
          screenshotPolicy: const ScreenshotPolicy(
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            EnterTextStep(
              finder: StepFinder.byKeyString('email_input'),
              text: 'admin@subsyra.com',
            ),
            EnterTextStep(
              finder: StepFinder.byKeyString('password_input'),
              text: '123',
            ),
            TapStep(finder: StepFinder.byKeyString('login_button')),
            AssertExistsStep(
              finder: StepFinder.byText(
                'Password must be at least 6 characters',
              ),
            ),
          ],
        ),

        // Test Case 5: Valid Credentials Form Entry
        ScenarioTest(
          name: 'Valid Credentials Entry Flow',
          group: 'Authentication',
          description:
              'Fills valid email and password credentials with screenshot audit trail',
          screenshotPolicy: const ScreenshotPolicy(
            captureBeforeTest: true,
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            EnterTextStep(
              finder: StepFinder.byKeyString('email_input'),
              text: 'admin@subsyra.com',
            ),
            EnterTextStep(
              finder: StepFinder.byKeyString('password_input'),
              text: 'SubsyraSecure2026!',
            ),
            AssertExistsStep(finder: StepFinder.byKeyString('login_button')),
            AssertTextStep(
              finder: StepFinder.byKeyString('email_input'),
              expectedText: 'admin@subsyra.com',
            ),
            AssertTextStep(
              finder: StepFinder.byKeyString('password_input'),
              expectedText: 'SubsyraSecure2026!',
            ),
          ],
        ),
      ],
    ),
  );
}

void _registerDashboardTests(ScenarioTestRegistry registry) {
  registry.registerSuite(
    ScenarioTestSuite(
      screenName: 'Dashboard Screen',
      tests: [
        // Test Case 1: Overview Header & KPI Metrics Smoke Check
        ScenarioTest(
          name: 'Verify Overview Header & KPI Metrics',
          group: 'Smoke',
          description:
              'Asserts Overview title, period filter, and all 4 KPI metric cards are displayed',
          screenshotPolicy: const ScreenshotPolicy(
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            SelectScenarioStep(scenarioId: 'executive_overview'),
            AssertExistsStep(finder: StepFinder.byKeyString('overview_title')),
            AssertExistsStep(finder: StepFinder.byKeyString('period_filter_button')),
            AssertExistsStep(finder: StepFinder.byText('Last 30 Days')),
            AssertExistsStep(
              finder: StepFinder.byText('Monthly Recurring Revenue'),
            ),
            AssertExistsStep(
              finder: StepFinder.byText('Active Subscriptions'),
            ),
            AssertExistsStep(finder: StepFinder.byText('Churn Rate')),
            AssertExistsStep(finder: StepFinder.byText('Overdue Invoices')),
            AssertExistsStep(finder: StepFinder.byText('₹ 50,000')),
            AssertExistsStep(finder: StepFinder.byText('1,240')),
          ],
        ),

        // Test Case 2: Subscription Summary Ledger Check
        ScenarioTest(
          name: 'Verify Subscription Summary Ledger',
          group: 'Smoke',
          description:
              'Asserts subscription table card, columns, plan filter, and customer entries exist',
          screenshotPolicy: const ScreenshotPolicy(
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            SelectScenarioStep(scenarioId: 'executive_overview'),
            AssertExistsStep(
              finder: StepFinder.byKeyString('subscription_summary_card'),
            ),
            AssertExistsStep(finder: StepFinder.byText('Subscription summary')),
            AssertExistsStep(finder: StepFinder.byKeyString('plan_filter_button')),
            AssertExistsStep(finder: StepFinder.byText('Customer')),
            AssertExistsStep(finder: StepFinder.byText('Renewal Date')),
            AssertExistsStep(finder: StepFinder.byText('Status')),
            AssertExistsStep(finder: StepFinder.byText('Northwind Labs')),
            AssertExistsStep(finder: StepFinder.byText('Acme Studio')),
            AssertExistsStep(finder: StepFinder.byText('Brightloop Co.')),
          ],
        ),

        // Test Case 3: Subscription Status Distribution Chart Check
        ScenarioTest(
          name: 'Verify Subscription Status Distribution',
          group: 'Analytics',
          description:
              'Asserts status chart card, dropdown filter, and distribution bars render properly',
          screenshotPolicy: const ScreenshotPolicy(
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            SelectScenarioStep(scenarioId: 'executive_overview'),
            AssertExistsStep(
              finder: StepFinder.byKeyString('subscription_status_chart_card'),
            ),
            AssertExistsStep(finder: StepFinder.byText('Subscription Status')),
            AssertExistsStep(
              finder: StepFinder.byKeyString('status_filter_button'),
            ),
            AssertExistsStep(finder: StepFinder.byText('Active')),
            AssertExistsStep(finder: StepFinder.byText('72%')),
            AssertExistsStep(finder: StepFinder.byText('Trialing')),
            AssertExistsStep(finder: StepFinder.byText('Past Due')),
            AssertExistsStep(finder: StepFinder.byText('Cancelled')),
          ],
        ),

        // Test Case 4: Period Filter Dropdown Interaction
        ScenarioTest(
          name: 'Verify Period Filter Selection',
          group: 'Interaction',
          description:
              'Interacts with period dropdown filter and selects a new timeframe',
          screenshotPolicy: const ScreenshotPolicy(
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            SelectScenarioStep(scenarioId: 'executive_overview'),
            AssertExistsStep(
              finder: StepFinder.byKeyString('period_filter_button'),
            ),
            TapStep(finder: StepFinder.byKeyString('period_filter_button')),
            WaitForWidgetStep(
              finder: StepFinder.byText('Last 7 Days'),
              waitTimeout: const Duration(seconds: 2),
            ),
            AssertExistsStep(finder: StepFinder.byText('Last 7 Days')),
            TapStep(finder: StepFinder.byText('Last 7 Days')),
            WaitForWidgetStep(
              finder: StepFinder.byText('Last 7 Days'),
              waitTimeout: const Duration(seconds: 2),
            ),
            AssertExistsStep(finder: StepFinder.byText('Last 7 Days')),
          ],
        ),

        // Test Case 5: Customer Account Hero View
        ScenarioTest(
          name: 'Customer Account Hero & Quick Actions',
          group: 'Customer',
          description:
              'Switches to Customer view and verifies active plan tier, billing info, and action buttons',
          screenshotPolicy: const ScreenshotPolicy(
            captureBeforeTest: true,
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            SelectScenarioStep(scenarioId: 'customer_account_hero'),
            AssertExistsStep(
              finder: StepFinder.byKeyString('customer_hero_card'),
            ),
            AssertExistsStep(finder: StepFinder.byText('Growth Plan')),
            AssertExistsStep(finder: StepFinder.byText('ACTIVE')),
            AssertExistsStep(
              finder: StepFinder.byKeyString('customer_view_invoices_btn'),
            ),
            AssertExistsStep(
              finder: StepFinder.byKeyString('customer_manage_plan_btn'),
            ),
            AssertExistsStep(finder: StepFinder.byText('View Invoices')),
            AssertExistsStep(finder: StepFinder.byText('Manage Plan')),
          ],
        ),

        // Test Case 6: Server Error Resilience & Retry Action
        ScenarioTest(
          name: 'Server Error Resilience',
          group: 'Errors',
          description:
              'Switches to Error state and verifies error message banner and retry action appear',
          screenshotPolicy: const ScreenshotPolicy(
            captureOnSuccess: true,
            captureOnFailure: true,
          ),
          steps: [
            SelectScenarioStep(scenarioId: 'server_error_500'),
            AssertExistsStep(
              finder: StepFinder.byKeyString('dashboard_error_banner'),
            ),
            AssertExistsStep(
              finder: StepFinder.byText(
                'Unable to load dashboard analytics. Please check your connection and retry.',
              ),
            ),
            AssertExistsStep(finder: StepFinder.byText('Retry')),
          ],
        ),
      ],
    ),
  );
}
