import Foundation

/// Immutable configuration required before any event or link is processed by the iOS SDK.
public struct CavlynConfiguration: Sendable {
    public let apiKey: String
    public let apiBaseUrl: String
    public let enableAutoAppOpen: Bool
    public let timeoutInterval: TimeInterval

    public init(
        apiKey: String,
        apiBaseUrl: String = "https://api.cavlyn.com",
        enableAutoAppOpen: Bool = true,
        timeoutInterval: TimeInterval = 10.0
    ) {
        precondition(!apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "apiKey must not be blank")
        precondition(apiBaseUrl.hasPrefix("https://") || apiBaseUrl.hasPrefix("http://"), "apiBaseUrl must be an absolute HTTP(S) URL")
        
        self.apiKey = apiKey
        self.apiBaseUrl = apiBaseUrl.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        self.enableAutoAppOpen = enableAutoAppOpen
        self.timeoutInterval = timeoutInterval
    }
}
