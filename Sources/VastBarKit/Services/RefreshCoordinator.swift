import Foundation

public final class RefreshCoordinator {
    private var task: Task<Void, Never>?

    public init() {}

    public func start(every interval: TimeInterval, operation: @escaping @Sendable () async -> Void) {
        stop()

        task = Task {
            while !Task.isCancelled {
                let duration = UInt64(max(interval, 30) * 1_000_000_000)
                try? await Task.sleep(nanoseconds: duration)
                if Task.isCancelled {
                    break
                }

                await operation()
            }
        }
    }

    public func stop() {
        task?.cancel()
        task = nil
    }

    deinit {
        stop()
    }
}
