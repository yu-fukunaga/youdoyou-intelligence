import Infrastructure
import Presentation
import SwiftUI

struct IOSMainView: View {
  let workLogRepository: WorkLogRepository
  @State private var workLogDraftStore: WorkLogDraftStore
  @Environment(WorkTopicStore.self) private var workTopicStore
  @StateObject private var navigationState = NavigationState()
  @State private var selectedTab = 0

  init(workLogRepository: WorkLogRepository) {
    self.workLogRepository = workLogRepository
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
      .environment(workLogDraftStore)
      .environment(workTopicStore)
      .environmentObject(navigationState)
      .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("navigateToWorkLogs"))) { _ in
        selectedTab = 0
      }

      .background(Color.systemGroupedBackground)

      if workLogDraftStore.isRunning {
        TimerBanner {
          navigationState.isShowingWorkLogCreate = true
        }
        .environment(workLogDraftStore)
        .environment(workTopicStore)
        .padding(.horizontal, 16)
        .padding(.bottom, 80)
      }
    }
    .sheet(isPresented: $navigationState.isShowingWorkLogCreate) {
      if let workTopicId = workLogDraftStore.activeWorkTopicId {
        WorkLogCreateView(workTopicId: workTopicId)
          .environment(workLogDraftStore)
          .environment(workTopicStore)
      }
    }
    .sheet(isPresented: $navigationState.isShowingSettings) {
      SettingsView()
    }
    .onAppear {
      workLogDraftStore.restore()
    }
    .onDisappear {
      workLogDraftStore.endLiveActivity()
    }
  }
}
