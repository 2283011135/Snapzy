//
//  ScreenshotReplayController.swift
//  Snapzy
//
//  Snipaste-style screenshot history replay: after starting a screenshot,
//  press , / . to browse recent screenshots, Enter to copy, P to pin.
//

import AppKit

@MainActor
final class ScreenshotReplayController {
  static let shared = ScreenshotReplayController()

  private var panel: NSPanel?
  private var canvas: ReplayCanvasView?
  private var records: [CaptureHistoryRecord] = []
  private var index = 0

  private init() {}

  func present(initialStep: Int) {
    let source = CaptureHistoryStore.shared.fetchRecords() ?? CaptureHistoryStore.shared.records
    let all = source
      .filter { $0.captureType == .screenshot && $0.fileExists }
      .sorted { $0.capturedAt > $1.capturedAt }
    guard !all.isEmpty else {
      NSSound.beep()
      return
    }
    records = all
    index = min(max(initialStep, 0), all.count - 1)
    showPanel()
    render()
  }

  private func showPanel() {
    if panel == nil {
      let screen = NSScreen.main?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1200, height: 800)
      let size = CGSize(width: min(screen.width * 0.8, 1100), height: min(screen.height * 0.8, 780))
      let frame = CGRect(x: screen.midX - size.width / 2, y: screen.midY - size.height / 2, width: size.width, height: size.height)
      let window = ReplayPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
      window.level = .floating
      window.isOpaque = false
      window.backgroundColor = .clear
      window.hasShadow = true
      window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
      let view = ReplayCanvasView(frame: CGRect(origin: .zero, size: size))
      view.autoresizingMask = [.width, .height]
      view.onKey = { [weak self] keyCode in self?.handleKey(keyCode) }
      window.contentView = view
      canvas = view
      panel = window
    }
    panel?.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    panel?.makeFirstResponder(canvas)
  }

  private func render() {
    guard let canvas, records.indices.contains(index) else { return }
    let record = records[index]
    let image = NSImage(contentsOf: record.fileURL)
    let dateText = record.formattedDate
    canvas.update(image: image, caption: "截图历史 \(index + 1)/\(records.count) · \(record.fileName) · \(dateText)", hint: ", 上一张   . 下一张   Enter 复制   P 贴图   Esc 关闭")
  }

  private func handleKey(_ keyCode: UInt16) {
    switch keyCode {
    case 53: close()
    case 43: // ,
      if index + 1 < records.count { index += 1; render() }
    case 47: // .
      if index > 0 { index -= 1; render() }
    case 36, 76: // Return / Enter
      copyCurrent()
    case 35: // P
      pinCurrent()
    default: break
    }
  }

  private func copyCurrent() {
    guard records.indices.contains(index), let image = NSImage(contentsOf: records[index].fileURL) else { return }
    let pb = NSPasteboard.general
    pb.clearContents()
    pb.writeObjects([image])
    close()
  }

  private func pinCurrent() {
    guard records.indices.contains(index), let image = NSImage(contentsOf: records[index].fileURL) else { return }
    close()
    ClipboardPinService.pin(image: image)
  }

  func close() {
    panel?.orderOut(nil)
  }
}

private final class ReplayPanel: NSPanel {
  override var canBecomeKey: Bool { true }
}

private final class ReplayCanvasView: NSView {
  var onKey: ((UInt16) -> Void)?
  private var image: NSImage?
  private var caption = ""
  private var hint = ""

  override var acceptsFirstResponder: Bool { true }
  override var isOpaque: Bool { true }

  func update(image: NSImage?, caption: String, hint: String) {
    self.image = image
    self.caption = caption
    self.hint = hint
    needsDisplay = true
  }

  override func keyDown(with event: NSEvent) {
    let flags = event.modifierFlags.intersection([.command, .option, .control])
    if flags.isEmpty {
      onKey?(event.keyCode)
    } else {
      super.keyDown(with: event)
    }
  }

  override func draw(_ dirtyRect: NSRect) {
    NSColor(calibratedWhite: 0.1, alpha: 0.96).setFill()
    bounds.fill()
    guard let image else { return }
    let footer: CGFloat = 48
    let imageRect = CGRect(x: 20, y: footer, width: bounds.width - 40, height: bounds.height - footer - 20)
    let size = image.size
    guard size.width > 0, size.height > 0 else { return }
    let scale = min(imageRect.width / size.width, imageRect.height / size.height)
    let drawSize = CGSize(width: size.width * scale, height: size.height * scale)
    let drawRect = CGRect(x: imageRect.midX - drawSize.width / 2, y: imageRect.midY - drawSize.height / 2, width: drawSize.width, height: drawSize.height)
    image.draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0)

    let captionAttrs: [NSAttributedString.Key: Any] = [
      .font: NSFont.systemFont(ofSize: 12, weight: .medium),
      .foregroundColor: NSColor.white,
    ]
    (caption as NSString).draw(at: CGPoint(x: 20, y: 26), withAttributes: captionAttrs)
    let hintAttrs: [NSAttributedString.Key: Any] = [
      .font: NSFont.systemFont(ofSize: 11, weight: .regular),
      .foregroundColor: NSColor(calibratedWhite: 0.75, alpha: 1),
    ]
    let hintSize = (hint as NSString).size(withAttributes: hintAttrs)
    (hint as NSString).draw(at: CGPoint(x: bounds.width - hintSize.width - 20, y: 26), withAttributes: hintAttrs)
  }
}
