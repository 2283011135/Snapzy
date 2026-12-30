//
//  AppCoordinator.swift
//  Snapzy
//
//  App lifecycle orchestration for startup, notifications, and shutdown.
//

import AppKit
import Combine
import Foundation

@MainActor
final class AppCoordinator {
  private let environment: AppEnvironment
  private var observers: [NSObjectProtocol] = []

  init(environment: AppEnvironment) {
    self.environment = environment
  }

  func applicationDidFinishLaunching() {
    AppIdentityManager.shared.refresh()
    DiagnosticLogger.shared.startSession()
    DiagnosticLogger.shared.log(.info, .lifecycle, "App launch sequence started")

    Task { await LoginItemManager.refreshedStatus() }

    let defaults = UserDefaults.standard
    if defaults.object(forKey: PreferencesKeys.diagnosticsRetentionDays) == nil {
      defaults.set(7, forKey: PreferencesKeys.diagnosticsRetentionDays)
    }
    if defaults.object(forKey: PreferencesKeys.urlSchemeEnabled) == nil {
      defaults.set(true, forKey: PreferencesKeys.urlSchemeEnabled)
    }
    if defaults.object(forKey: PreferencesKeys.cliEnabled) == nil {
      defaults.set(true, forKey: PreferencesKeys.cliEnabled)
    }

    // History defaults
    if defaults.object(forKey: PreferencesKeys.historyEnabled) == nil {
      defaults.set(true, forKey: PreferencesKeys.historyEnabled)
    }
    if defaults.object(forKey: PreferencesKeys.historyRetentionDays) == nil {
      defaults.set(30, forKey: PreferencesKeys.historyRetentionDays)
    }
    if defaults.object(forKey: PreferencesKeys.historyMaxCount) == nil {
      defaults.set(500, forKey: PreferencesKeys.historyMaxCount)
    }
    if defaults.object(forKey: PreferencesKeys.historyOpenOnLaunch) == nil {
      defaults.set(false, forKey: PreferencesKeys.historyOpenOnLaunch)
    }

    let configurationAutoImportResult = applyUserConfigurationIfNeeded()
    startConfigurationSync(after: configurationAutoImportResult)

    RecordingMetadataCleanupScheduler.shared.start()
    CaptureHistoryRetentionService.shared.start()

    AppStatusBarController.shared.setup(viewModel: environment.screenCaptureViewModel)

    // First launch without Screen Recording permission: prompt once so capture menus are usable.
    Task { @MainActor [environment] in
      try? await Task.sleep(nanoseconds: 1_500_000_000)
      let viewModel = environment.screenCaptureViewModel
      let key = "didAutoRequestScreenRecordingPermission.v1"
      guard !viewModel.hasPermission, !defaults.bool(forKey: key) else { return }
      defaults.set(true, forKey: key)
      viewModel.requestPermission()
    }

    CLIServer.shared.startIfEnabled()
    OCRWarmUpService.shared.start()

    observeNotifications()
  }

  func applicationWillTerminate() {
    flushConfigurationSyncBeforeTermination()
    CLIServer.shared.shutdown()
    DiagnosticLogger.shared.log(.info, .lifecycle, "App terminated normally")
    RecordingMetadataCleanupScheduler.shared.stop()
    SnapzyConfigurationSyncCoordinator.shared.stop()

    for observer in observers {
      NotificationCenter.default.removeObserver(observer)
    }
    observers.removeAll()
  }

  func handleDeepLink(_ url: URL) {
    SnapzyDeepLinkHandler(screenCaptureViewModel: environment.screenCaptureViewModel)
      .handle(url)
  }

  private func observeNotifications() {
    DiagnosticLogger.shared.log(.debug, .lifecycle, "App notifications observed")
  }

  private func applyUserConfigurationIfNeeded() -> SnapzyConfigurationAutoImportResult {
    SnapzyConfigurationAutoImporter.applyIfNeededOnLaunch()
  }

  private func startConfigurationSync(after autoImportResult: SnapzyConfigurationAutoImportResult) {
    let coordinator = SnapzyConfigurationSyncCoordinator.shared
    coordinator.start()
    guard autoImportResult.status != .applied else { return }
    coordinator.scheduleSync(reason: .appLaunch)
  }

  private func flushConfigurationSyncBeforeTermination() {
    do {
      try SnapzyConfigurationSyncCoordinator.shared.flushPendingSync(reason: .appTerminate)
    } catch {
      DiagnosticLogger.shared.logError(.preferences, error, "TOML configuration sync before termination failed")
    }
  }
}
