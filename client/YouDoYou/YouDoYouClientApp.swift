import AppRoot
import FirebaseCore
import GoogleSignIn
import SwiftUI

@main
struct YouDoYouClientApp: App {
  init() {
    configureFirebase()

    if let clientID = FirebaseApp.app()?.options.clientID {
      GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
    }
  }

  var body: some Scene {
    WindowGroup {
      ContentView()
        .onOpenURL { url in
          GIDSignIn.sharedInstance.handle(url)
        }
    }
  }
}
