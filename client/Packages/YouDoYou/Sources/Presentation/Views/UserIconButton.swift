import SwiftUI

struct UserIconButton: View {
  @Environment(AuthStore.self) var authStore
  @State private var isShowingSettings = false

  var body: some View {
    Button {
      isShowingSettings = true
    } label: {
      if let photoURL = authStore.user?.photoURL {
        AsyncImage(url: photoURL) { image in
          image
            .resizable()
            .scaledToFill()
        } placeholder: {
          Circle()
            .fill(Color.systemGray5)
        }
        .frame(width: 32, height: 32)
        .clipShape(Circle())
      }
      else {
        Text(initial)
          .font(.subheadline)
          .fontWeight(.bold)
          .foregroundStyle(.white)
          .frame(width: 32, height: 32)
          .background(
            LinearGradient(
              colors: [
                Color(red: 1.0, green: 0.54, blue: 0.24),
                Color(red: 0.94, green: 0.34, blue: 0.06),
              ],
              startPoint: .topLeading,
              endPoint: .bottomTrailing
            ),
            in: Circle()
          )
      }
    }
    .accessibilityLabel("設定")
    .sheet(isPresented: $isShowingSettings) {
      SettingsView()
    }
  }

  private var initial: String {
    let name = [authStore.user?.displayName, authStore.user?.email]
      .compactMap { $0 }
      .first { !$0.isEmpty }
    return name?.prefix(1).uppercased() ?? ""
  }
}
