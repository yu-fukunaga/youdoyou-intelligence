import Infrastructure
import Presentation
import SwiftUI

struct IOSMainView: View {
  private let workLogRepository: WorkLogRepository
  @State private var workTopicStore: WorkTopicStore
  @State private var workLogStore: WorkLogStore
  @State private var workLogDraftStore: WorkLogDraftStore
  @State private var isShowingWorkLogCreate = false
  @State private var selectedTab: MainTab = .work

  init(uid: String) {
    let workLogRepository = WorkLogRepository(uid: uid)
    self.workLogRepository = workLogRepository
    self._workTopicStore = State(
      initialValue: WorkTopicStore(workTopicRepository: WorkTopicRepository(uid: uid))
    )
    self._workLogStore = State(
      initialValue: WorkLogStore(workLogRepository: workLogRepository)
    )
    self._workLogDraftStore = State(
      initialValue: WorkLogDraftStore(
        workLogRepository: workLogRepository,
        authRepository: AuthRepository()
      )
    )
  }

  var body: some View {

    ZStack(alignment: .bottom) {
      TabView(selection: $selectedTab) {
        Tab("Work", systemImage: "stopwatch", value: .work) {
          NavigationStack {
            WorkView(workLogRepository: workLogRepository)
          }
        }

        Tab("Threads", systemImage: "bubble.left", value: .threads) {
          NavigationStack {
            ComingSoonView(title: "Threads")
          }
        }

        Tab("You", systemImage: "person", value: .you) {
          NavigationStack {
            ComingSoonView(title: "You")
          }
        }

        Tab("AI Office", systemImage: "building.2", value: .aiOffice) {
          NavigationStack {
            ComingSoonView(title: "AI Office")
          }
        }
      }
      .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("navigateToWorkLogs"))) { _ in
        selectedTab = .work
      }

      .background(Color.systemGroupedBackground)

      if workLogDraftStore.isRunning {
        TimerBanner {
          isShowingWorkLogCreate = true
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 80)
      }
    }
    .sheet(isPresented: $isShowingWorkLogCreate) {
      if let workTopicId = workLogDraftStore.activeWorkTopicId {
        WorkLogCreateView(workTopicId: workTopicId)
      }
    }
    .environment(workTopicStore)
    .environment(workLogStore)
    .environment(workLogDraftStore)
    .onAppear {
      workTopicStore.start()
      workLogStore.start()
      workLogDraftStore.restore()
    }
    .onDisappear {
      workTopicStore.stop()
      workLogStore.stop()
      workLogDraftStore.endLiveActivity()
    }
  }
}

private enum MainTab {
  case work
  case threads
  case you
  case aiOffice
}
