import Observation

@Observable
final class ConfirmationViewModel {
    enum Phase {
        case notRegistered
        case registering
        case ready
        case confirming
        case confirmed
    }

    let action: ConfirmationAction
    private(set) var phase: Phase
    private(set) var failure: ConfirmationFailure?

    init(
        action: ConfirmationAction = .sample,
        phase: Phase = .notRegistered,
        failure: ConfirmationFailure? = nil
    ) {
        self.action = action
        self.phase = phase
        self.failure = failure
    }

    func register() async {
        guard phase == .notRegistered else { return }
        failure = nil
        phase = .registering
        await simulateWork()
        phase = .ready
    }

    func confirm() async {
        guard phase == .ready || phase == .confirmed else { return }
        failure = nil
        phase = .confirming
        await simulateWork()
        phase = .confirmed
    }

    func reset() {
        guard phase == .ready || phase == .confirmed else { return }
        failure = nil
        phase = .notRegistered
    }

    /// Placeholder until the key and the server exist.
    private func simulateWork() async {
        try? await Task.sleep(for: .seconds(1))
    }
}
