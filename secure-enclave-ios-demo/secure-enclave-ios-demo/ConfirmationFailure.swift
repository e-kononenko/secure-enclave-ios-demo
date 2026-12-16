enum ConfirmationFailure: Error {
    case cancelled
    case lockedOut
    case faceIDNotSetUp
    case rejectedByServer
    case unknown

    var message: String {
        switch self {
        case .cancelled: "Face ID was cancelled"
        case .lockedOut: "Face ID is locked. Lock your iPhone, unlock it with the passcode and try again."
        case .faceIDNotSetUp: "Face ID is not set up. You can set it up in Settings."
        case .rejectedByServer: "The server rejected the signature"
        case .unknown: "Something went wrong. Try again."
        }
    }
}
