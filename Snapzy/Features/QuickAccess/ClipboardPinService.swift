//
//  ClipboardPinService.swift
//  Snapzy
//
//  Pins an image from the system clipboard as a floating pin window.
//

import AppKit

@MainActor
enum ClipboardPinService {
  /// Pin the current clipboard image to the screen.
  static func pinFromClipboard() {
    guard let image = NSImage(pasteboard: .general) else {
      NSSound.beep()
      return
    }
    pin(image: image)
  }

  /// Pin an image to the screen as a floating pin window.
  static func pin(image: NSImage) {
    guard image.size.width > 0, image.size.height > 0 else {
      NSSound.beep()
      return
    }
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent("SnapzyClipboardPins", isDirectory: true)
    try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let fileURL = directory.appendingPathComponent(UUID().uuidString + ".png")
    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:]) else {
      NSSound.beep()
      return
    }
    do {
      try png.write(to: fileURL)
    } catch {
      NSSound.beep()
      return
    }
    let item = QuickAccessItem(url: fileURL, thumbnail: image)
    _ = QuickAccessPinWindowManager.shared.show(
      item: item,
      onClose: { try? FileManager.default.removeItem(at: fileURL) },
      onUserClose: { _ in }
    )
  }
}
