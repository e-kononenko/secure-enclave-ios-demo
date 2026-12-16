import ConfirmationKit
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
    private let service: any ConfirmationService

    init(
        action: ConfirmationAction = .sample,
        service: any ConfirmationService = DefaultConfirmationService(),
        phase: Phase = .notRegistered,
        failure: ConfirmationFailure? = nil
    ) {
        self.action = action
        self.service = service
        self.phase = phase
        self.failure = failure
    }

    func register() async {
        guard phase == .notRegistered else { return }
        failure = nil
        phase = .registering
        do throws(ConfirmationFailure) {
            try await service.register()
            phase = .ready
        } catch {
            failure = error
            phase = .notRegistered
        }
    }

    func confirm() async {
        guard phase == .ready || phase == .confirmed else { return }
        failure = nil
        phase = .confirming
        do throws(ConfirmationFailure) {
            try await service.confirm(action)
            phase = .confirmed
        } catch {
            failure = error
            phase = .ready
        }
    }

    func reset() {
        guard phase == .ready || phase == .confirmed else { return }
        service.reset()
        failure = nil
        phase = .notRegistered
    }
}
