//
//  QuickAccessActionPerformer.swift
//  Snapzy
//
//  Copies a Quick Access card item to the clipboard.
//

import AppKit
import Foundation

@MainActor
final class QuickAccessActionPerformer {
  static let shared = QuickAccessActionPerformer()

  func upload(_ item: QuickAccessItem) async throws -> CloudUploadResult {
    throw CloudError.unavailable
  }

  /// Copies the item: image data for screenshots, a file reference for videos.
  func copy(_ item: QuickAccessItem) async {
    let pasteboard = NSPasteboard.general
    if item.isVideo {
      pasteboard.clearContents()
      pasteboard.writeObjects([item.url as NSURL])
      return
    }
    guard let image = NSImage(contentsOf: item.url) else {
      DiagnosticLogger.shared.log(.warning, .clipboard, "Quick access copy failed to load image", context: ["fileName": item.url.lastPathComponent])
      return
    }
    pasteboard.clearContents()
    pasteboard.writeObjects([image])
  }
}
