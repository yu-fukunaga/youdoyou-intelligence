import Infrastructure
import Presentation
import SwiftUI

struct IOSMainView: View {
  private let workLogRepository: WorkLogRepository
  @State private var workTopicStore: WorkTopicStore
  @State private var workLogStore: WorkLogStore
  @State private var workLogDraftStore: WorkLogDraftStore
  @StateObject private var navigationState = NavigationState()
  @State private var selectedTab = 0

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
        NavigationStack {
          HomeView(workLogRepository: workLogRepository)
        }
        .tabItem {
          Label("Home", systemImage: "house")
        }
        .tag(0)

        NavigationStack {
          ReportView(repository: workLogRepository)
        }
        .tabItem {
          Label("Reports", systemImage: "chart.bar.xaxis")
        }
        .tag(1)
      }
      .environmentObject(navigationState)
      .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("navigateToWorkLogs"))) { _ in
        selectedTab = 0
      }

      .background(Color.systemGroupedBackground)

      if workLogDraftStore.isRunning {
        TimerBanner {
          navigationState.isShowingWorkLogCreate = true
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 80)
      }
    }
    .sheet(isPresented: $navigationState.isShowingWorkLogCreate) {
      if let workTopicId = workLogDraftStore.activeWorkTopicId {
        WorkLogCreateView(workTopicId: workTopicId)
      }
    }
    .sheet(isPresented: $navigationState.isShowingSettings) {
      SettingsView()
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
