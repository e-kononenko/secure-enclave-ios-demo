enum ConfirmationFailure: Error {
    case cancelled
    case passcodeNotSet
    case rejectedByServer
    case unknown

    var message: String {
        switch self {
        case .cancelled: "Confirmation was cancelled"
        case .passcodeNotSet: "Your iPhone has no passcode. Set one in Settings and try again."
        case .rejectedByServer: "The server rejected the signature"
        case .unknown: "Something went wrong. Try again."
        }
    }
}
