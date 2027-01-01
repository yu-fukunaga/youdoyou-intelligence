import SwiftUI

public struct SettingsView: View {
  @Environment(AuthStore.self) private var authStore
  @Environment(\.dismiss) private var dismiss
  @State private var isConfirmingSignOut = false

  public init() {}

  public var body: some View {
    NavigationStack {
      List {
        Section("アカウント") {
          if let email = authStore.user?.email {
            LabeledContent("メールアドレス", value: email)
          }

          Button("サインアウト", role: .destructive) {
            isConfirmingSignOut = true
          }
          .confirmationDialog(
            "サインアウトしますか？",
            isPresented: $isConfirmingSignOut,
            titleVisibility: .visible
          ) {
            Button("サインアウト", role: .destructive) {
              try? authStore.signOut()
            }
          }
        }

        Section("このアプリについて") {
          LabeledContent("バージョン", value: appVersion)
        }
      }
      .navigationTitle("設定")
      .toolbarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("完了") {
            dismiss()
          }
        }
      }
    }
  }

  private var appVersion: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
  }
}
