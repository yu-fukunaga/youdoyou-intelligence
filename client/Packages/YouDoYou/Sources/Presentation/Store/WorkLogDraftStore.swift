import ActivityKit
import Combine
import Domain
import Foundation
import Observation

#if os(iOS)
  import TimerLiveActivityAttributes
#endif

public enum WorkLogDraftStoreError: LocalizedError {
  case invalidTimeRange

  public var errorDescription: String? {
    switch self {
    case .invalidTimeRange:
      return "終了時間は開始時間より後に設定してください"
    }
  }
}

@Observable
@MainActor
public final class WorkLogDraftStore {
  public var startDate: Date?
  public var endDate: Date?
  public var displayTime = "0:00:00"
  public var activeWorkTopicId: String?
  public var comment: String = "" {
    didSet {
      if isRunning {
        UserDefaults.standard.set(comment, forKey: Keys.comment)
      }
    }
  }

  private let workLogRepository: any WorkLogRepositoryProtocol
  private let authRepository: any AuthRepositoryProtocol

  private var timerPublisher: AnyCancellable?

  public var isRunning: Bool {
    timerPublisher != nil
  }

  public var isReadyToPost: Bool {
    guard let start = startDate, let end = endDate else { return false }
    return start < end
  }

  private enum Keys {
    #if DEBUG
      private static let prefix = "emulator."
    #else
      private static let prefix = ""
    #endif

    static let userId = prefix + "timerUserId"
    static let startDate = prefix + "timerStartedAt"
    static let workTopicId = prefix + "timerWorkTopicId"
    static let workTopicTitle = prefix + "timerWorkTopicTitle"
    static let comment = prefix + "timerComment"
  }

  public init(workLogRepository: any WorkLogRepositoryProtocol, authRepository: any AuthRepositoryProtocol) {
    self.workLogRepository = workLogRepository
    self.authRepository = authRepository
    restore()
  }

  public func start(workTopicId: String) {
    let now = Date()
    startDate = now
    activeWorkTopicId = workTopicId

    // 永続化
    UserDefaults.standard.set(authRepository.currentUser?.id, forKey: Keys.userId)
    UserDefaults.standard.set(now, forKey: Keys.startDate)
    UserDefaults.standard.set(workTopicId, forKey: Keys.workTopicId)
    UserDefaults.standard.set(comment, forKey: Keys.comment)

    startTicking()
  }

  public func startTimer(workTopicId: String, title: String) {
    start(workTopicId: workTopicId)
    UserDefaults.standard.set(title, forKey: Keys.workTopicTitle)
    requestLiveActivity(title: title)
  }

  private func requestLiveActivity(title: String) {
    #if os(iOS)
      do {
        _ = try ActivityKit.Activity<TimerLiveActivityAttributes>.request(
          attributes: TimerLiveActivityAttributes(
            title: title,
            startDate: startDate ?? Date()
          ),
          content: ActivityContent(
            state: TimerLiveActivityAttributes.ContentState(emoji: title),
            staleDate: nil
          ),
          pushType: nil
        )
      }
      catch {
        print("Failed to start Live Activity: \(error.localizedDescription)")
      }
    #endif
  }

  public func stopTimer() {
    guard startDate != nil else { return }
    timerPublisher?.cancel()
    timerPublisher = nil
    clearPersisted()
    endDate = Date()
    endLiveActivity()
  }

  public func post() async throws {
    guard let start = startDate, let end = endDate, start < end else {
      throw WorkLogDraftStoreError.invalidTimeRange
    }
    guard let workTopicId = activeWorkTopicId else {
      throw WorkLogDraftStoreError.invalidTimeRange
    }

    let workLog = WorkLog(
      workTopicId: workTopicId,
      startTime: start,
      endTime: end,
      comment: comment,
    )

    try await workLogRepository.add(workLog)
    reset()
  }

  public func reset() {
    timerPublisher?.cancel()
    timerPublisher = nil
    startDate = nil
    endDate = nil
    displayTime = "0:00:00"
    activeWorkTopicId = nil
    clearPersisted()
    endLiveActivity()
  }

  private func endLiveActivity() {
    #if os(iOS)
      Task {
        for activity in ActivityKit.Activity<TimerLiveActivityAttributes>.activities {
          await activity.end(nil, dismissalPolicy: .immediate)
        }
      }
    #endif
  }

  // アプリ起動時に復元
  private func restore() {
    guard
      let userId = UserDefaults.standard.string(forKey: Keys.userId),
      userId == authRepository.currentUser?.id,
      let startDate = UserDefaults.standard.object(forKey: Keys.startDate) as? Date,
      let workTopicId = UserDefaults.standard.string(forKey: Keys.workTopicId)
    else { return }

    self.startDate = startDate
    self.activeWorkTopicId = workTopicId
    self.comment = UserDefaults.standard.string(forKey: Keys.comment) ?? ""
    startTicking()

    var hasNoActiveLiveActivity = false
    #if os(iOS)
      hasNoActiveLiveActivity = ActivityKit.Activity<TimerLiveActivityAttributes>.activities.isEmpty
    #endif
    if hasNoActiveLiveActivity {
      let title = UserDefaults.standard.string(forKey: Keys.workTopicTitle) ?? ""
      requestLiveActivity(title: title)
    }
  }

  private func startTicking() {
    timerPublisher = Timer.publish(every: 1.0, on: .main, in: .common)
      .autoconnect()
      .sink { [weak self] now in
        self?.updateDisplayTime(currentDate: now)
      }
  }

  private func clearPersisted() {
    UserDefaults.standard.removeObject(forKey: Keys.userId)
    UserDefaults.standard.removeObject(forKey: Keys.startDate)
    UserDefaults.standard.removeObject(forKey: Keys.workTopicId)
    UserDefaults.standard.removeObject(forKey: Keys.workTopicTitle)
    UserDefaults.standard.removeObject(forKey: Keys.comment)
  }

  private func updateDisplayTime(currentDate: Date) {
    guard let start = startDate else {
      displayTime = "0:00:00"
      return
    }

    let elapsed = currentDate.timeIntervalSince(start)
    let hours = Int(elapsed) / 3600
    let minutes = (Int(elapsed) % 3600) / 60
    let seconds = Int(elapsed) % 60
    displayTime = String(format: "%d:%02d:%02d", hours, minutes, seconds)
  }
}
