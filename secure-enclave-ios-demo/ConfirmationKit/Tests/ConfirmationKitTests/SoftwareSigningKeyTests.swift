import ConfirmationKit
import CryptoKit
import Foundation
import Testing

struct SoftwareSigningKeyTests {
    private let key = SoftwareSigningKey()
    private let data = Data("Friday, 14:00".utf8)

    @Test func signatureIsValidForSameDataAndKey() async throws {
        let signature = try await key.signature(for: data)

        #expect(try isValid(signature, for: data, publicKey: key.publicKey))
    }

    @Test func signatureIsInvalidForChangedData() async throws {
        let signature = try await key.signature(for: data)
        let changedData = Data("Monday, 14:00".utf8)

        #expect(try !isValid(signature, for: changedData, publicKey: key.publicKey))
    }

    @Test func signatureIsInvalidForAnotherKey() async throws {
        let signature = try await key.signature(for: data)
        let anotherKey = SoftwareSigningKey()

        #expect(try !isValid(signature, for: data, publicKey: anotherKey.publicKey))
    }

    private func isValid(_ signature: Data, for data: Data, publicKey: Data) throws -> Bool {
        let publicKey = try P256.Signing.PublicKey(x963Representation: publicKey)
        let signature = try P256.Signing.ECDSASignature(derRepresentation: signature)
        return publicKey.isValidSignature(signature, for: data)
    }
}
