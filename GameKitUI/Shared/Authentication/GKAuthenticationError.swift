import Foundation

public struct GKAuthenticationError {
    let message: String

    init(message: String) {
        self.message = message
    }
}

extension GKAuthenticationError: LocalizedError {
    public var errorDescription: String? { return message }
}
