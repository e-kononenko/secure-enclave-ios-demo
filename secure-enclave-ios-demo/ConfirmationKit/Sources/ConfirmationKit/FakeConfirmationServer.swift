import CryptoKit
import Foundation

/// Stands in for a real server. It knows one device and one open confirmation.
public actor FakeConfirmationServer: ConfirmationServerProtocol {
    private let challengeLifetime: TimeInterval
    private var publicKey: P256.Signing.PublicKey?
    private var pendingConfirmation: PendingConfirmation?

    public init(challengeLifetime: TimeInterval = 60) {
        self.challengeLifetime = challengeLifetime
    }

    public func register(publicKey: Data) throws {
        self.publicKey = try P256.Signing.PublicKey(x963Representation: publicKey)
        pendingConfirmation = nil
    }

    /// A new challenge replaces the previous one.
    public func makeChallenge(for action: ConfirmationAction) throws -> Data {
        guard publicKey != nil else { throw ConfirmationServerFailure.notRegistered }

        // The system random number generator is cryptographically secure.
        let challenge = Data((0..<32).map { _ in UInt8.random(in: .min ... .max) })
        pendingConfirmation = PendingConfirmation(
            message: ConfirmationMessage(challenge: challenge, action: action),
            expiresAt: Date.now.addingTimeInterval(challengeLifetime)
        )
        return challenge
    }

    public func confirm(signature: Data) throws {
        guard let publicKey else { throw ConfirmationServerFailure.notRegistered }
        guard let pendingConfirmation else { throw ConfirmationServerFailure.noActiveChallenge }

        // A challenge works only once, even if the check below fails.
        self.pendingConfirmation = nil

        guard Date.now < pendingConfirmation.expiresAt else { throw ConfirmationServerFailure.challengeExpired }

        // The server checks its own copy of the message and doesn't ask the app what it signed.
        let message = try pendingConfirmation.message.encoded()
        guard
            let signature = try? P256.Signing.ECDSASignature(derRepresentation: signature),
            publicKey.isValidSignature(signature, for: message)
        else {
            throw ConfirmationServerFailure.invalidSignature
        }
    }
}
