#if os(macOS)
  import Presentation
  import SwiftUI

  struct MacOSMainView: View {
    let uid: String
    @EnvironmentObject private var authState: AuthState
    @State private var selection: SidebarItem? = .workLogs

    var body: some View {
      NavigationSplitView {
        List(selection: $selection) {
          Section("記録") {
            row(.workLogs)
            row(.topics)
          }
          Section("AI") {
            row(.threads)
            row(.meetings)
            row(.interviews)
          }
        }
      } detail: {
        VStack(spacing: 16) {
          Text(selection?.title ?? "")
            .font(.title)
          Button("Sign Out") {
            try? authState.signOut()
          }
        }
      }
    }

    private func row(_ item: SidebarItem) -> some View {
      Label(item.title, systemImage: item.systemImage)
        .tag(item)
    }
  }

  private enum SidebarItem: Hashable {
    case workLogs
    case topics
    case threads
    case meetings
    case interviews

    var title: String {
      switch self {
      case .workLogs: "記録一覧"
      case .topics: "トピック"
      case .threads: "スレッド"
      case .meetings: "AI会議"
      case .interviews: "模擬面接"
      }
    }

    var systemImage: String {
      switch self {
      case .workLogs: "list.bullet"
      case .topics: "square.grid.2x2"
      case .threads: "bubble.left"
      case .meetings: "person.2"
      case .interviews: "video"
      }
    }
  }
#endif
