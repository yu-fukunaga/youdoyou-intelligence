import Domain
import Infrastructure
import Presentation
import SwiftUI

public struct RootView: View {
  @State private var authStore = AuthStore(repository: AuthRepository())

  public init() {}

  public var body: some View {
    Group {
      if authStore.isLoading {
        ProgressView()
      }
      else if let user = authStore.user {
        Group {
          #if os(macOS)
            MacOSMainView(uid: user.id)
          #else
            IOSMainView(uid: user.id)
          #endif
        }
        .id(user.id)
      }
      else {
        LoginView()
      }
    }
    .environment(authStore)
    .onAppear { authStore.start() }
    .onDisappear { authStore.stop() }
  }

}
