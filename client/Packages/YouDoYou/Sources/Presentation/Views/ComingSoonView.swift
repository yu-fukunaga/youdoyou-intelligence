import SwiftUI

public struct ComingSoonView: View {
  private let title: String

  public init(title: String) {
    self.title = title
  }

  public var body: some View {
    Text("Coming soon")
      .foregroundStyle(.secondary)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color.systemGroupedBackground)
      .navigationTitle(title)
      .toolbarTitleDisplayMode(.automatic)
      .toolbar {
        ToolbarItem(placement: .primaryAction) {
          UserIconButton()
        }
      }
  }
}
