import Domain
import Observation

@Observable
@MainActor
public final class WorkLogStore {
  // Sorted most recent first by the repository.
  public private(set) var workLogs: [WorkLog] = []

  private let workLogRepository: any WorkLogRepositoryProtocol
  private var workLogListener: (any ListenerHandle)?

  public init(workLogRepository: any WorkLogRepositoryProtocol) {
    self.workLogRepository = workLogRepository
  }

  public func start() {
    workLogListener = workLogRepository.observe { [weak self] workLogs in
      self?.workLogs = workLogs
    }
  }

  public func stop() {
    workLogListener?.remove()
    workLogListener = nil
  }
}
