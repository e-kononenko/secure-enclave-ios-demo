#if targetEnvironment(simulator) || os(macOS)

import CryptoKit
import Foundation

// For simulator. Less secure than a Secure Enclave key
public struct SoftwareSigningKey: SigningKey {
    private let privateKey = P256.Signing.PrivateKey()

    public init() {}

    public var publicKey: Data {
        privateKey.publicKey.x963Representation
    }

    public func signature(for data: Data) async throws -> Data {
        try privateKey.signature(for: data).derRepresentation
    }
}

#endif
