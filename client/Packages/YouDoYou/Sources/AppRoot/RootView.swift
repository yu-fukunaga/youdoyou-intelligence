import Domain
import Infrastructure
import Presentation
import SwiftUI

public struct RootView: View {
  @StateObject private var authState = AuthState(repository: AuthRepository())

  public init() {}

  public var body: some View {
    Group {
      if authState.isLoading {
        ProgressView()
      }
      else if let user = authState.user {
        MainView(uid: user.id).id(user.id)
      }
      else {
        LoginView()
      }
    }
    .environmentObject(authState)
    .onAppear { authState.start() }
    .onDisappear { authState.stop() }
  }

}
