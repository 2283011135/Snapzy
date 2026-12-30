import SwiftUI

struct PreferencesSidebarProfileHeader: View {
  let isSelected: Bool
  let action: () -> Void
  @State private var isHovering = false

  private var appVersion: String {
    let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    return "v\(version)"
  }

  var body: some View {
    Button(action: action) {
      HStack(spacing: 10) {
        PreferencesAppIconImage(size: 40)
          .shadow(color: Color.black.opacity(0.15), radius: 3, y: 1)
        VStack(alignment: .leading, spacing: 1) {
          Text(verbatim: "Snapzy")
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundStyle(.primary)
            .lineLimit(1)
          Text(verbatim: appVersion)
            .font(.system(size: 11.5))
            .foregroundStyle(.secondary)
            .lineLimit(1)
        }
        Spacer(minLength: 0)
      }
      .padding(.horizontal, 6)
      .frame(height: 54)
      .background {
        Radius.rect(Radius.card)
          .fill(Color.primary.opacity(isSelected ? 0.08 : (isHovering ? 0.045 : 0)))
      }
      .contentShape(Radius.rect(Radius.card))
    }
    .buttonStyle(.plain)
    .onHover { isHovering = $0 }
    .help(L10n.Preferences.aboutTab)
  }
}
