//
//  PreferencesTranslateSettingsView.swift
//  Snapzy
//
//  Minimal translation settings after removing remote AI providers.
//

import SwiftUI

struct TranslateSettingsView: View {
  var body: some View {
    Form {
      Section(L10n.Translate.actionTitle) {
        Text("截图翻译使用 macOS 系统自带翻译，无需额外配置。")
          .font(.callout)
          .foregroundStyle(.secondary)
      }
    }
    .formStyle(.grouped)
  }
}
