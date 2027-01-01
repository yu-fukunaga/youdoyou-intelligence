import Infrastructure
import Presentation
import SwiftUI

struct MainView: View {
  @State private var workLogRepository: WorkLogRepository

  @State private var workTopicStore: WorkTopicStore

  init(uid: String) {
    _workTopicStore = State(
      initialValue: WorkTopicStore(workTopicRepository: WorkTopicRepository(uid: uid))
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
    .environment(workTopicStore)
    .onAppear {
      workTopicStore.start()
    }
    .onDisappear {
      workTopicStore.stop()
    }
  }
}
