import Infrastructure
import Presentation
import SwiftUI

struct MainView: View {
  @State private var workLogRepository: WorkLogRepository

  @StateObject private var appState: AppState

  init(uid: String) {
    _appState = StateObject(
      wrappedValue: AppState(workTopicRepository: WorkTopicRepository(uid: uid))
    )
    self.workLogRepository = WorkLogRepository(uid: uid)
  }

  var body: some View {
    Group {
      #if os(macOS)
        MacOSMainView()
      #else
        IOSMainView(workLogRepository: workLogRepository)
      #endif
    }
    .environmentObject(appState)
    .onAppear {
      appState.start()
    }
    .onDisappear {
      appState.stop()
    }
  }
}
