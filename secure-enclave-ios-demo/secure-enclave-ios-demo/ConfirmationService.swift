import ConfirmationKit

protocol ConfirmationService {
    func register() async throws(ConfirmationFailure)
    func confirm(_ action: ConfirmationAction) async throws(ConfirmationFailure)
    func reset()
}

final class DefaultConfirmationService: ConfirmationService {
    private let server: any ConfirmationServerProtocol
    private var key: (any SigningKey)?

    init(server: any ConfirmationServerProtocol = FakeConfirmationServer()) {
        self.server = server
    }

    func register() async throws(ConfirmationFailure) {
        do {
            let key = try makeKey()
            try await server.register(publicKey: key.publicKey)
            self.key = key
        } catch {
            throw ConfirmationFailure(error)
        }
    }

    func confirm(_ action: ConfirmationAction) async throws(ConfirmationFailure) {
        guard let key else { throw .unknown }

        do {
            let challenge = try await server.makeChallenge(for: action)
            let message = ConfirmationMessage(challenge: challenge, action: action)
            let signature = try await key.signature(for: message.encoded())
            try await server.confirm(signature: signature)
        } catch {
            throw ConfirmationFailure(error)
        }
    }

    func reset() {
        key = nil
    }

    private func makeKey() throws -> any SigningKey {
        #if targetEnvironment(simulator)
        SoftwareSigningKey()
        #else
        // The Secure Enclave key comes in the next step.
        throw ConfirmationFailure.unknown
        #endif
    }
}

private extension ConfirmationFailure {
    init(_ error: any Error) {
        switch error {
        case is ConfirmationServerFailure: self = .rejectedByServer
        default: self = .unknown
        }
    }
}
