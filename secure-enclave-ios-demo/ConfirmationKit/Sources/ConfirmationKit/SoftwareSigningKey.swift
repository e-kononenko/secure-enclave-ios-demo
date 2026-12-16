#if targetEnvironment(simulator) || os(macOS)

import CryptoKit
import Foundation

/// A key in the app's memory, for the simulator and for tests.
///
/// It is less secure than a Secure Enclave key, so it doesn't exist in iPhone builds.
public struct SoftwareSigningKey: SigningKey {
    private let privateKey = P256.Signing.PrivateKey()

    public init() {}

    public var publicKey: P256.Signing.PublicKey {
        privateKey.publicKey
    }

    public func signature(for data: Data) async throws -> P256.Signing.ECDSASignature {
        try privateKey.signature(for: data)
    }
}

#endif
