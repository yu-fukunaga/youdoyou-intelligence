import Foundation

public struct WorkLog: Identifiable, Sendable {
  public var id: String
  public var workTopicId: String
  public var skillIds: [String]
  public var startTime: Date
  public var endTime: Date
  public var comment: String
  public var createTime: Date?
  public var updateTime: Date?

  public init(
    id: String = UUID.v7().uuidString,
    workTopicId: String,
    skillIds: [String] = [],
    startTime: Date,
    endTime: Date,
    comment: String,
    createTime: Date? = nil,
    updateTime: Date? = nil
  ) {
    self.id = id
    self.workTopicId = workTopicId
    self.skillIds = skillIds
    self.startTime = startTime
    self.endTime = endTime
    self.comment = comment
    self.createTime = createTime
    self.updateTime = updateTime
  }
}
