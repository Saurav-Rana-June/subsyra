import 'package:scenario_kit_flutter/scenario_kit_flutter.dart';

/// Registers functional test suites for in-app live testing and automated CI execution.
void registerAppFunctionalTests() {
  final registry = ScenarioTestRegistry.instance;

  // Idempotency check: avoid duplicate registration across hot reloads or test setups
  if (registry.findSuite('Login Screen') != null) {
    return;
  }

  // 1. Register test suite for the Login Screen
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
