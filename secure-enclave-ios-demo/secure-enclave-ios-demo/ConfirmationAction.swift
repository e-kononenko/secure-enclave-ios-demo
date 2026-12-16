/// What the user confirms, for example an appointment.
struct ConfirmationAction {
    let id: String
    let title: String
    let details: String
}

extension ConfirmationAction {
    static let sample = ConfirmationAction(
        id: "appointment-123",
        title: "Viewing appointment",
        details: "Friday, 14:00"
    )
}
