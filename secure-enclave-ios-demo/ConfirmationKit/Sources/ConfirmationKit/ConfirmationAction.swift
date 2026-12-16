/// What the user confirms, for example an appointment.
public struct ConfirmationAction: Codable, Sendable {
    public let id: String
    public let title: String
    public let details: String

    public init(id: String, title: String, details: String) {
        self.id = id
        self.title = title
        self.details = details
    }
}
