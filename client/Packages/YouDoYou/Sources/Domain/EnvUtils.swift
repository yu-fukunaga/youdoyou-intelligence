// Placed in Domain so both Presentation (LoginView) and AppCore (FirebaseConfigurator)
// can access it without introducing a cross-layer dependency.
import Foundation

#if DEBUG
  public enum EnvUtils {
    public static var isSimulator: Bool {
      ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] != nil
    }

    public static let emulatorHost = "localhost"
  }
#endif
