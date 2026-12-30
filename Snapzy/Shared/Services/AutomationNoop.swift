//
//  AutomationNoop.swift
//  Snapzy
//
//  No-op hooks left after the automation pipeline was removed.
//

import AppKit
import Combine
import Foundation
import SwiftUI

enum AutomationStepError: Error {
  case noFile
  case renderFailed
  case noLink
}

@MainActor
final class AutomationRunner {
  static let shared = AutomationRunner()

  struct CaptureSpec {
    var recordingOutput: RecordingOutputMode?
  }

  struct PendingAutomation {
    var captureSpec: CaptureSpec?
  }

  private init() {}

  func abandon(routing: PostCaptureRouting) {}
  func saveToExportOverride(for routing: PostCaptureRouting) -> Bool? { nil }
  func pendingAutomation(for routing: PostCaptureRouting) -> PendingAutomation? { nil }
  func complete(runID: UUID, capturedURLs: [URL]) async {}
  func noteCaptureContext(_ context: Any) {}
}

@MainActor
final class AutomationFileOriginTracker {
  static let shared = AutomationFileOriginTracker()
  private init() {}
  func markWritten(_ urls: [URL]) {}
}

@MainActor
final class AutomationEventMonitor {
  static let shared = AutomationEventMonitor()
  private init() {}
  func captureSaved(type: CaptureType, urls: [URL]) {}
}

@MainActor
final class ScreenMemoryCoordinator {
  static let shared = ScreenMemoryCoordinator()
  private init() {}
  var isCaptureOverlayActive: Bool { false }
  var hasActiveCards: Bool { false }
  var areCardsHidden: Bool { false }
  func start() {}
  func flush() {}
  func startCapture(isOtherCaptureBusy: (() -> Bool)? = nil) {}
  func startScrollingCapture(isOtherCaptureBusy: (() -> Bool)? = nil) {}
  func cancelActiveCapture() {}
  func toggleCardsVisibility() {}
}

@MainActor
final class CursorBubbleController {
  static let shared = CursorBubbleController()
  private init() {}
  func show(_ message: String) {}
}

@MainActor
final class CloudUploadHistoryWindowController {
  static let shared = CloudUploadHistoryWindowController()
  private init() {}
  func toggleWindow() -> Bool { false }
}

// MARK: - Cloud uploads (removed; inert placeholders)

struct CloudUploadResult {
  let publicURL: URL
  let key: String
}

enum CloudError: LocalizedError {
  case fileNotFound(URL)
  case unavailable
  var errorDescription: String? { "云端上传功能已移除" }
}

@MainActor
final class CloudShareService {
  static let shared = CloudShareService()
  private init() {}
  func upload(fileURL: URL, replacingKey: String? = nil) async throws -> CloudUploadResult {
    throw CloudError.unavailable
  }
}

@MainActor
final class CloudManager: ObservableObject {
  static let shared = CloudManager()
  private init() {}
  var isConfigured: Bool { false }
  func reloadStateFromDefaults() {}
  func clearConfiguration() {}
  func deleteByKey(key: String) async throws {}
  func upload(fileURL: URL, existingKey: String? = nil) async throws -> CloudUploadResult {
    throw CloudError.unavailable
  }
}

struct HistoryCloudUploadOverlayView: View {
  let state: HistoryCloudUploadState
  var body: some View { EmptyView() }
}

enum AnnotateAgentCLIKind: String, CaseIterable, Identifiable {
  case claudeCode = "claude"
  case codex = "codex"
  case opencode = "opencode"
  var id: String { rawValue }
  var displayName: String { rawValue.capitalized }
}

struct AgentCLITextRunner {
  let kind: AnnotateAgentCLIKind
  init(kind: AnnotateAgentCLIKind) { self.kind = kind }
  func complete(_ prompt: String) async throws -> String { throw CloudError.unavailable }
}
