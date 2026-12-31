import Domain
import Foundation

extension WorkLog {
  /// Converts the Firestore DTO into the hand-written domain model.
  /// Returns nil if `id` is unset, which only happens before Firestore assigns one.
  func toDomainModel() -> Domain.WorkLog? {
    guard let id else { return nil }
    return Domain.WorkLog(
      id: id,
      workTopicId: workTopicId,
      skillIds: skillIds,
      startTime: startTime,
      endTime: endTime,
      comment: comment,
      createTime: createTime,
      updateTime: updateTime
    )
  }
}

extension Domain.WorkLog {
  func toDTO() -> WorkLog {
    var dto = WorkLog(
      workTopicId: workTopicId,
      skillIds: skillIds,
      startTime: startTime,
      endTime: endTime,
      comment: comment,
    )
    dto.createTime = createTime
    return dto
  }
}
