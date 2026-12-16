import Foundation

/// What the app signs and the server checks: the server's challenge together with the action.
public struct ConfirmationMessage: Codable, Sendable {
    public let challenge: Data
    public let action: ConfirmationAction

    public init(challenge: Data, action: ConfirmationAction) {
        self.challenge = challenge
        self.action = action
    }

    /// The app and the server must get exactly the same bytes, so the keys are always in the same order.
    public func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return try encoder.encode(self)
    }
}
