import Infrastructure
import Presentation
import SwiftUI

struct MainView: View {
  @State private var workLogRepository: WorkLogRepository

  @StateObject private var appState = AppState(workTopicRepository: WorkTopicRepository())

  init(uid: String) {
    self.workLogRepository = WorkLogRepository()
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
