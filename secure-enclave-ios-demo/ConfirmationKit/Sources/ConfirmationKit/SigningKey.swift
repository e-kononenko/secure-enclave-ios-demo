import Foundation

// A P-256 key that can sign data.
public protocol SigningKey: Sendable {
    // The server uses this key to check signatures. X9.63 format.
    var publicKey: Data { get }

    func signature(for data: Data) async throws -> Data
}
