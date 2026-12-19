import Domain
import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import FirebaseStorage

public func configureFirebase() {
  #if DEBUG
    configureWithEmulator()
  #else
    FirebaseApp.configure()
  #endif
}

#if DEBUG
  private func configureWithEmulator() {
    FirebaseApp.configure(options: emulatorOptions())

    let host = "localhost"
    let firestoreSettings = Firestore.firestore().settings
    firestoreSettings.host = "\(host):8080"
    firestoreSettings.cacheSettings = MemoryCacheSettings()
    firestoreSettings.isSSLEnabled = false
    Firestore.firestore().settings = firestoreSettings

    Storage.storage().useEmulator(withHost: host, port: 9199)
    Auth.auth().useEmulator(withHost: host, port: 9099)
  }

  private func emulatorOptions() -> FirebaseOptions {
    let options = FirebaseOptions(
      googleAppID: "1:000000000000:ios:0000000000000000",
      gcmSenderID: "000000000000"
    )
    options.apiKey = "dummy-api-key"
    options.clientID = "000000000000-dummy.apps.googleusercontent.com"
    options.projectID = "firebase-emulator"
    options.storageBucket = "firebase-emulator.firebasestorage.app"
    return options
  }
#endif
