import 'package:scenario_kit_flutter/scenario_kit_flutter.dart';
import 'package:subsyra/config.dart';

/// Central gate for Scenario Kit overlays and in-app test tooling.
///
/// When [AppConfig.scenarioKitEnabled] is `false`, screens render their default
/// scenario only (no floating trigger or developer panel).
class SubsyraScenarioKit extends ScenarioKit {
  const SubsyraScenarioKit({
    super.key,
    super.scenarios,
    super.registry,
    super.controller,
    super.child,
    super.contentMode,
    super.initialScenarioId,
    bool? enabled,
    super.showFloatingTrigger,
    super.floatingTriggerAlignment,
    super.theme,
    super.emptyBuilder,
    super.testRegistry,
    super.persistence,
    super.hideOverlayWhileTestsRun,
    super.screenName,
    super.onNavigateToScreen,
  }) : super(enabled: enabled ?? AppConfig.scenarioKitEnabled);
}