import CryptoKit
import Foundation
import Security

public struct SecureEnclaveSigningKey: SigningKey {
    // encrypted reference to the real private key
    private let privateKey: SecureEnclave.P256.Signing.PrivateKey

    public init() throws {
        // creating a new private key
        let accessControl = try Self.makeAccessControl()
        privateKey = try SecureEnclave.P256.Signing
            .PrivateKey(accessControl: accessControl)
    }

    public var publicKey: Data {
        privateKey.publicKey.x963Representation
    }

    // Blocks its thread while Face ID or the passcode prompt is on screen, so it must not run on the main actor.
    public func signature(for data: Data) async throws -> Data {
    @concurrent public func signature(for data: Data) async throws -> Data {
        try privateKey.signature(for: data).derRepresentation
    }

    private static func makeAccessControl() throws -> SecAccessControl {
        var error: Unmanaged<CFError>?
        guard let accessControl = SecAccessControlCreateWithFlags(
            nil,
            // Only on this device, while it is unlocked and has a passcode
            kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
            // Face ID, Touch ID or passcode
            [.privateKeyUsage, .userPresence],
            &error
        ) else {
            // The function always sets the error when it returns nil.
            throw error!.takeRetainedValue()
        }
        return accessControl
    }
}
