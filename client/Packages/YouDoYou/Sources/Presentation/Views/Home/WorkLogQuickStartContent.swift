import Domain
import SwiftUI

struct WorkLogQuickStartContent: View {
  @Environment(WorkTopicStore.self) private var workTopicStore
  @Environment(WorkLogStore.self) private var workLogStore
  @State private var startingWorkTopic: WorkTopic?

  var body: some View {
    HStack(spacing: 12) {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 8) {
          ForEach(workLogStore.workLogs.recentWorkTopics(in: workTopicStore.workTopics, limit: 6)) { workTopic in
            Button {
              startingWorkTopic = workTopic
            } label: {
              workTopicThumbnail(workTopic)
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
          }
        }
      }

      Divider()
        .frame(height: 40)

      NavigationLink(destination: WorkTopicsView(workTopics: workTopicStore.workTopics)) {
        VStack(spacing: 4) {
          Image(systemName: "folder.fill")
            .font(.title2)
            .foregroundColor(.indigo)

          Text("すべて")
            .font(.caption2)
            .foregroundColor(.primary)
        }
        .frame(width: 56)
      }
    }
    .sheet(item: $startingWorkTopic) { workTopic in
      WorkLogCreateView(workTopicId: workTopic.id)
        .presentationCornerRadius(16)
    }
  }

  @ViewBuilder
  private func workTopicThumbnail(_ workTopic: WorkTopic) -> some View {
    if let urlString = workTopic.imageUrl, let url = URL(string: urlString), !urlString.isEmpty {
      AsyncImage(url: url) { image in
        image
          .resizable()
          .scaledToFill()
      } placeholder: {
        Color.systemGray5
      }
    }
    else {
      Color.systemGray5
    }
  }
}
