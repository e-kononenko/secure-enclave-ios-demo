import ConfirmationKit
import Foundation
import Testing

struct SoftwareSigningKeyTests {
    private let key = SoftwareSigningKey()
    private let data = Data("Friday, 14:00".utf8)

    @Test func signatureIsValidForSameDataAndKey() async throws {
        let signature = try await key.signature(for: data)

        #expect(key.publicKey.isValidSignature(signature, for: data))
    }

    @Test func signatureIsInvalidForChangedData() async throws {
        let signature = try await key.signature(for: data)
        let changedData = Data("Monday, 14:00".utf8)

        #expect(!key.publicKey.isValidSignature(signature, for: changedData))
    }

    @Test func signatureIsInvalidForAnotherKey() async throws {
        let signature = try await key.signature(for: data)
        let anotherKey = SoftwareSigningKey()

        #expect(!anotherKey.publicKey.isValidSignature(signature, for: data))
    }
}
