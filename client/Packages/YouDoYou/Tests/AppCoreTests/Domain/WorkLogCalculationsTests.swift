import Domain
import Foundation
import Testing

private let calendar: Calendar = {
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
  return calendar
}()

private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
  calendar.date(from: DateComponents(year: 2026, month: 1, day: day, hour: hour, minute: minute))!
}

private func workLog(_ start: Date, _ end: Date, workTopicId: String = "wt1") -> WorkLog {
  WorkLog(workTopicId: workTopicId, startTime: start, endTime: end, comment: "")
}

struct WorkLog_IsStartedTests {

  static let cases: [(start: Date, expected: Bool)] = [
    (date(1, 23, 59), false),
    (date(2, 0), true),
    (date(2, 23, 59), true),
    (date(3, 0), false),
  ]
  @Test(arguments: cases)
  func isStarted_test(start: Date, expected: Bool) {
    let log = workLog(start, start.addingTimeInterval(3600))
    #expect(log.isStarted(on: date(2, 12), calendar: calendar) == expected)
  }
}

struct WorkLog_TotalDurationTests {

  @Test func totalDuration_sumsAllWorkLogs() {
    let logs = [
      workLog(date(1, 9), date(1, 10, 30)),
      workLog(date(1, 13), date(1, 13, 15)),
    ]
    #expect(logs.totalDuration == 105 * 60)
  }

  @Test func totalDuration_isZeroWhenEmpty() {
    #expect([WorkLog]().totalDuration == 0)
  }
}

struct WorkLog_DurationsByHourTests {

  @Test func durationsByHour_splitsAtHourBoundaries() {
    let logs = [workLog(date(1, 9, 30), date(1, 11, 15))]
    #expect(logs.durationsByHour(calendar: calendar) == [9: 30 * 60, 10: 60 * 60, 11: 15 * 60])
  }

  @Test func durationsByHour_sumsWorkLogsInTheSameHour() {
    let logs = [
      workLog(date(1, 9), date(1, 9, 10)),
      workLog(date(1, 9, 30), date(1, 9, 50)),
    ]
    #expect(logs.durationsByHour(calendar: calendar) == [9: 30 * 60])
  }

  @Test func durationsByHour_isEmptyWhenNoWorkLogs() {
    #expect([WorkLog]().durationsByHour(calendar: calendar).isEmpty)
  }
}

struct WorkLog_RecentWorkTopicsTests {

  private let workTopics = ["wt1", "wt2", "wt3"].map { WorkTopic(id: $0, title: $0) }

  private func logs(_ workTopicIds: String...) -> [WorkLog] {
    workTopicIds.map { workLog(date(1, 9), date(1, 10), workTopicId: $0) }
  }

  @Test func recentWorkTopics_keepsFirstAppearanceOrderWithoutDuplicates() {
    let result = logs("wt2", "wt1", "wt2", "wt3").recentWorkTopics(in: workTopics, limit: 6)
    #expect(result.map(\.id) == ["wt2", "wt1", "wt3"])
  }

  @Test func recentWorkTopics_stopsAtLimit() {
    let result = logs("wt1", "wt2", "wt3").recentWorkTopics(in: workTopics, limit: 2)
    #expect(result.map(\.id) == ["wt1", "wt2"])
  }

  @Test func recentWorkTopics_skipsUnknownWorkTopics() {
    let result = logs("deleted", "wt1").recentWorkTopics(in: workTopics, limit: 1)
    #expect(result.map(\.id) == ["wt1"])
  }
}
