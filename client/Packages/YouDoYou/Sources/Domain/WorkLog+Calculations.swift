import Foundation

extension WorkLog {
  public var duration: TimeInterval {
    endTime.timeIntervalSince(startTime)
  }

  public func isStarted(on day: Date, calendar: Calendar = .current) -> Bool {
    calendar.isDate(startTime, inSameDayAs: day)
  }
}

extension Sequence where Element == WorkLog {
  public var totalDuration: TimeInterval {
    reduce(0) { $0 + $1.duration }
  }

  /// Time spent in each hour of the day (0...23). Work logs are split at hour boundaries.
  public func durationsByHour(calendar: Calendar = .current) -> [Int: TimeInterval] {
    var durations: [Int: TimeInterval] = [:]

    for workLog in self {
      var cursor = workLog.startTime
      while cursor < workLog.endTime, let hourInterval = calendar.dateInterval(of: .hour, for: cursor) {
        let segmentEnd = Swift.min(workLog.endTime, hourInterval.end)
        durations[calendar.component(.hour, from: cursor), default: 0] += segmentEnd.timeIntervalSince(cursor)
        cursor = segmentEnd
      }
    }

    return durations
  }

  /// Work topics in the order they first appear. Expects the work logs to be sorted most recent first.
  public func recentWorkTopics(in workTopics: [WorkTopic], limit: Int) -> [WorkTopic] {
    var seenWorkTopicIds = Set<String>()
    var result: [WorkTopic] = []

    for workLog in self {
      guard result.count < limit else { break }
      guard seenWorkTopicIds.insert(workLog.workTopicId).inserted else { continue }
      if let workTopic = workTopics.first(where: { $0.id == workLog.workTopicId }) {
        result.append(workTopic)
      }
    }

    return result
  }
}
