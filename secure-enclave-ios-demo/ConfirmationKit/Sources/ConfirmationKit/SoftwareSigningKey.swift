#if targetEnvironment(simulator) || os(macOS)

import CryptoKit
import Foundation

/// A key in the app's memory, for the simulator and for tests.
///
/// It is less secure than a Secure Enclave key, so it doesn't exist in iPhone builds.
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
