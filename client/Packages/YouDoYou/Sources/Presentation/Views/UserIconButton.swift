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
        Circle()
          .fill(Color.systemGray5)
          .frame(width: 32, height: 32)
      }
    }
    .sheet(isPresented: $isShowingSettings) {
      SettingsView()
    }
  }
}
