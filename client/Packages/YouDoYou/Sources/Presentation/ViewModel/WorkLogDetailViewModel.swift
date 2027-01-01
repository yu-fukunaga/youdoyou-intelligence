import Domain
import Foundation

@MainActor
public class WorkLogDetailViewModel: ObservableObject {
  @Published public var isDeleted = false
  @Published public var isUpdated = false
  @Published public var error: String?
  @Published public var workTopic: WorkTopic?
  @Published public var workLog: WorkLog

  // 編集用
  @Published public var content: String
  @Published public var startDate: Date
  @Published public var endDate: Date

  private let repository: any WorkLogRepositoryProtocol

  public var isEdited: Bool {
    content != workLog.comment || startDate != workLog.startTime || endDate != workLog.endTime
  }

  public var isValid: Bool {
    !content.isEmpty && startDate < endDate
  }

  public init(
    workLog: WorkLog,
    workTopicStore: WorkTopicStore,
    repository: any WorkLogRepositoryProtocol
  ) {
    self.workLog = workLog
    self.repository = repository
    self.content = workLog.comment
    self.startDate = workLog.startTime
    self.endDate = workLog.endTime
    self.workTopic = workTopicStore.workTopics.first { $0.id == workLog.workTopicId }
  }

  public func delete() async {
    do {
      try await repository.delete(id: workLog.id)
      isDeleted = true
    }
    catch {
      self.error = error.localizedDescription
    }
  }

  public func update() async {
    guard startDate < endDate else {
      error = "終了時間は開始時間より後に設定してください"
      return
    }

    var updated = workLog
    updated.comment = content
    updated.startTime = startDate
    updated.endTime = endDate

    do {
      try await repository.update(updated)
      workLog = updated
      isUpdated = true
    }
    catch {
      self.error = error.localizedDescription
    }
  }
}
