import Domain
import SwiftUI

struct WorkLogsView: View {
  @Environment(WorkLogStore.self) private var workLogStore
  let repository: any WorkLogRepositoryProtocol

  var body: some View {
    ScrollView {
      TimelineView(.everyMinute) { context in
        LazyVStack(alignment: .leading, spacing: 24) {
          Text("Today")
            .font(.title2)
            .fontWeight(.bold)
            .padding(.horizontal)

          ForEach(workLogStore.workLogs.filter { $0.isStarted(on: context.date) }) { workLog in
            WorkLogCard(workLog: workLog, repository: repository)
          }

          Text("Recent WorkLog")
            .font(.title2)
            .fontWeight(.bold)
            .padding(.horizontal)

          ForEach(workLogStore.workLogs.filter { !$0.isStarted(on: context.date) }) { workLog in
            WorkLogCard(workLog: workLog, repository: repository)
          }
        }
        .padding(16)
      }
    }
    .toolbar {
      ToolbarItem(placement: .primaryAction) {
        UserIconButton()
      }
    }
    .background(Color.systemGroupedBackground)
  }
}
