//
//  HistoryContextMenu.swift
//  Snapzy
//
//  Context menu for history items
//

import SwiftUI

struct HistoryContextMenu: View {
  let record: CaptureHistoryRecord
  @ObservedObject private var manager = HistoryFloatingManager.shared

  private var hasLinkedVideoProject: Bool {
    record.captureType == .video && record.hasLinkedProject
  }

  var body: some View {
    if hasLinkedVideoProject {
      Button(L10n.VideoEditor.projectContextOpenProject) {
        HistoryWindowController.shared.openItem(record, preferLinkedProject: true)
      }

      Button(L10n.VideoEditor.projectContextEditOriginalVideo) {
        HistoryWindowController.shared.openItem(record, preferLinkedProject: false)
      }
      .disabled(!record.fileExists)

      Button(L10n.VideoEditor.projectContextRevealProject) {
        HistoryWindowController.shared.revealLinkedProject(record)
      }

      Button(L10n.VideoEditor.projectContextUnlinkProject) {
        CaptureHistoryStore.shared.updateProjectLink(id: record.id, projectURL: nil)
      }

      Divider()
    }

    Button(L10n.Common.openInFinder) {
      FileRevealer.reveal([record.fileURL])
    }
    .disabled(!record.fileExists)

    Button(L10n.Common.copy) {
      HistoryWindowController.shared.copyToClipboard([record])
    }
    .disabled(!record.fileExists)

    Button(L10n.CaptureRename.menuItem) {
      // After the menu closes, so the dialog is not opened mid menu tracking.
      // As a modal interaction, so the floating panel stays open (and gets focus
      // back) while the dialog takes key focus.
      DispatchQueue.main.async {
        _ = HistoryFloatingManager.shared.performModalInteraction {
          CaptureFileRenamePrompt.run(for: record.fileURL)
        }
      }
    }
    .disabled(!record.fileExists)

    if !hasLinkedVideoProject {
      Button(L10n.Common.edit) {
        HistoryWindowController.shared.openItem(record)
      }
    }

    Divider()

    Button(L10n.Common.delete) {
      HistoryWindowController.shared.deleteRecords([record], asksConfirmation: false)
    }
  }
}

