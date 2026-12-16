import Foundation

struct DiagnosticItem: Identifiable {
    enum State {
        case passed
        case informational
        case unavailable
    }

    let id: String
    let title: String
    let detail: String
    let state: State
}
