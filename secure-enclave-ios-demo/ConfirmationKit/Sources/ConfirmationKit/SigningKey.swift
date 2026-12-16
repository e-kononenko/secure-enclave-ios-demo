import Foundation

/// A P-256 key that can sign data.
///
/// There is no access to the private key, because a Secure Enclave key can't provide it.
public protocol SigningKey: Sendable {
    /// The server uses this key to check signatures. X9.63 format.
    var publicKey: Data { get }

    /// Returns the signature in DER format.
    ///
    /// Asynchronous, because the user may have to pass Face ID, Touch ID or enter the passcode first.
    func signature(for data: Data) async throws -> Data
}
