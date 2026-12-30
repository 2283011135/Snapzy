//
//  LegacyFeatureShims.swift
//  Snapzy
//
//  Minimal placeholders that keep removed AI/Agent entry points inert.
//

import AppKit
import Combine
import SwiftUI

// MARK: - Annotate AI (removed; inert placeholders)

extension Notification.Name {
  static let annotateAgentWillOpenSettings = Notification.Name("annotateAgentWillOpenSettings")
}

enum AnnotateAgentProviderResolver {
  static var isFeatureAvailable: Bool { false }
}

enum AnnotateAgentPhase: Equatable {
  case idle
}

@MainActor
final class AnnotateAgentController: ObservableObject {
  @Published var phase: AnnotateAgentPhase = .idle
  var isRunning: Bool { false }
  var isPromptPresented: Bool { false }
  var isDockExpanded: Bool { false }
  var isAvailable: Bool { false }
  init(state: AnnotateState) {}
  func stop() {}
  func dismissPrompt() {}
  func collapseDock() {}
  func focusPrompt() {}
  func togglePrompt() {}
}

enum PromptTextField {
  static func isEditing(in window: NSWindow?) -> Bool { false }
}

struct AnnotateAIDockView: View {
  let state: AnnotateState
  let maxWidth: CGFloat
  init(state: AnnotateState, maxWidth: CGFloat) {
    self.state = state
    self.maxWidth = maxWidth
  }
  var body: some View { EmptyView() }
}

enum AnnotateAgentGlyph {
  static let symbolName = "sparkles"
}

struct AnnotateAgentOverlayView: View {
  let agent: AnnotateAgentController
  let scale: CGFloat
  let canvasBounds: CGRect
  var cornerRadius: CGFloat = 0
  init(agent: AnnotateAgentController, scale: CGFloat, canvasBounds: CGRect, cornerRadius: CGFloat = 0) {
    self.agent = agent
    self.scale = scale
    self.canvasBounds = canvasBounds
    self.cornerRadius = cornerRadius
  }
  var body: some View { EmptyView() }
}

struct AnnotateAgentNoticePill: View {
  let agent: AnnotateAgentController
  let state: AnnotateState
  init(agent: AnnotateAgentController, state: AnnotateState) {
    self.agent = agent
    self.state = state
  }
  var body: some View { EmptyView() }
}

// MARK: - Video editor AI (removed; inert placeholders)

enum VideoEditorAILayout: String, Equatable {
  case sidebar
  case dock
  static let defaultValue: VideoEditorAILayout = .sidebar
}

@MainActor
final class VideoEditorCaptionTranslator {}

struct VideoEditorCaptionTranslationHost: ViewModifier {
  let translator: VideoEditorCaptionTranslator
  func body(content: Content) -> some View { content }
}

@MainActor
final class VideoEditorAgentController: ObservableObject {
  struct Chrome: Equatable {
    var isRunning: Bool = false
    var isPromptPresented: Bool = false
    var allowsPlainKeyShortcuts: Bool = true
  }
  @Published var chrome = Chrome()
  var chromePublisher: AnyPublisher<Chrome, Never> { $chrome.eraseToAnyPublisher() }
  var isAvailable: Bool { false }
  init(state: VideoEditorState) {}
  func togglePrompt() {}
  func stop() {}
  func handleShortcut(isFieldEditing: Bool) {}
}

struct VideoEditorAIPanelView: View {
  static let width: CGFloat = 320
  static let inset: CGFloat = 0
  let state: VideoEditorState
  init(state: VideoEditorState) { self.state = state }
  var body: some View { EmptyView() }
}

struct VideoEditorAIDockView: View {
  let state: VideoEditorState
  let maxWidth: CGFloat
  init(state: VideoEditorState, maxWidth: CGFloat) {
    self.state = state
    self.maxWidth = maxWidth
  }
  var body: some View { EmptyView() }
}
