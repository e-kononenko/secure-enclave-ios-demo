import ConfirmationKit
import Foundation
import Testing

struct FakeConfirmationServerTests {
    private let server = FakeConfirmationServer()
    private let key = SoftwareSigningKey()
    private let friday = ConfirmationAction(id: "1", title: "Appointment", details: "Friday, 14:00")
    private let monday = ConfirmationAction(id: "1", title: "Appointment", details: "Monday, 14:00")

    @Test func acceptsCorrectSignature() async throws {
        try await server.register(publicKey: key.publicKey.x963Representation)
        let challenge = try await server.makeChallenge(for: friday)

        try await server.confirm(signature: sign(friday, challenge: challenge, with: key))
    }

    @Test func rejectsChangedAction() async throws {
        try await server.register(publicKey: key.publicKey.x963Representation)
        let challenge = try await server.makeChallenge(for: friday)
        let signature = try await sign(monday, challenge: challenge, with: key)

        await #expect(throws: ConfirmationServerFailure.invalidSignature) {
            try await server.confirm(signature: signature)
        }
    }

    @Test func rejectsAnotherKey() async throws {
        try await server.register(publicKey: key.publicKey.x963Representation)
        let challenge = try await server.makeChallenge(for: friday)
        let signature = try await sign(friday, challenge: challenge, with: SoftwareSigningKey())

        await #expect(throws: ConfirmationServerFailure.invalidSignature) {
            try await server.confirm(signature: signature)
        }
    }

    @Test func rejectsSameSignatureTwice() async throws {
        try await server.register(publicKey: key.publicKey.x963Representation)
        let challenge = try await server.makeChallenge(for: friday)
        let signature = try await sign(friday, challenge: challenge, with: key)
        try await server.confirm(signature: signature)

        await #expect(throws: ConfirmationServerFailure.noActiveChallenge) {
            try await server.confirm(signature: signature)
        }
    }

    @Test func rejectsOldSignatureForNewChallenge() async throws {
        try await server.register(publicKey: key.publicKey.x963Representation)
        let oldChallenge = try await server.makeChallenge(for: friday)
        let oldSignature = try await sign(friday, challenge: oldChallenge, with: key)
        _ = try await server.makeChallenge(for: friday)

        await #expect(throws: ConfirmationServerFailure.invalidSignature) {
            try await server.confirm(signature: oldSignature)
        }
    }

    @Test func rejectsExpiredChallenge() async throws {
        let server = FakeConfirmationServer(challengeLifetime: 0)
        try await server.register(publicKey: key.publicKey.x963Representation)
        let challenge = try await server.makeChallenge(for: friday)
        let signature = try await sign(friday, challenge: challenge, with: key)

        await #expect(throws: ConfirmationServerFailure.challengeExpired) {
            try await server.confirm(signature: signature)
        }
    }

    @Test func givesNoChallengeWithoutRegistration() async {
        await #expect(throws: ConfirmationServerFailure.notRegistered) {
            try await server.makeChallenge(for: friday)
        }
    }

    private func sign(
        _ action: ConfirmationAction,
        challenge: Data,
        with key: SoftwareSigningKey
    ) async throws -> Data {
        let message = ConfirmationMessage(challenge: challenge, action: action)
        return try await key.signature(for: message.encoded()).derRepresentation
    }
}
