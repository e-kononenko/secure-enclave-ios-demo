import Foundation

public protocol ConfirmationServerProtocol: Sendable {
    func register(publicKey: Data) async throws

    // Returns a one-time challenge
    func makeChallenge(for action: ConfirmationAction) async throws -> Data

    // Expecting the signature in DER format.
    func confirm(signature: Data) async throws
}

public enum ConfirmationServerFailure: Error {
    case notRegistered
    case noActiveChallenge
    case challengeExpired
    case invalidSignature
}
