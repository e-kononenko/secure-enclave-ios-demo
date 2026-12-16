import Foundation

/// What the app needs from the server. Keys and signatures travel as bytes.
public protocol ConfirmationServerProtocol: Sendable {
    /// Expects the public key in X9.63 format.
    func register(publicKey: Data) async throws

    /// Returns a one-time challenge, which the app signs together with the action.
    func makeChallenge(for action: ConfirmationAction) async throws -> Data

    /// Expects the signature in DER format. Throws if the server rejects it.
    func confirm(signature: Data) async throws
}

public enum ConfirmationServerFailure: Error {
    case notRegistered
    case noActiveChallenge
    case challengeExpired
    case invalidSignature
}
