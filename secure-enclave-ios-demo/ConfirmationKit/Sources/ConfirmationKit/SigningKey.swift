import CryptoKit
import Foundation

/// A key that can sign data.
///
/// There is no access to the private key, because a Secure Enclave key can't provide it.
public protocol SigningKey: Sendable {
    /// The server uses this key to check signatures.
    var publicKey: P256.Signing.PublicKey { get }

    /// Asynchronous, because the user may have to pass Face ID first.
    func signature(for data: Data) async throws -> P256.Signing.ECDSASignature
}
