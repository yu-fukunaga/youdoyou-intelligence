import Foundation

public struct WorkTopic: Identifiable, Sendable {
  public var id: String
  public var title: String
  public var description: String?
  public var imageUrl: String?
  public var createTime: Date?
  public var updateTime: Date?

  public init(
    id: String = UUID.v7().uuidString,
    title: String,
    description: String? = nil,
    imageUrl: String? = nil,
    createTime: Date? = nil,
    updateTime: Date? = nil
  ) {
    self.id = id
    self.title = title
    self.description = description
    self.imageUrl = imageUrl
    self.createTime = createTime
    self.updateTime = updateTime
  }
}
