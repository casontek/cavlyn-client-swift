import Foundation

internal protocol DeepLinkRepositoryProtocol: Sendable {
    func readInitial() -> DynamicLink?
    func saveInitial(_ link: DynamicLink)
    func readCurrent() -> DynamicLink?
    func saveCurrent(_ link: DynamicLink)
}

internal final class UserDefaultsDeepLinkRepository: DeepLinkRepositoryProtocol, @unchecked Sendable {
    private let defaults: UserDefaults
    private let parser: UniversalLinkParser
    private let initialUriKey = "com.cavlyn.sdk.initial_uri"
    private let currentUriKey = "com.cavlyn.sdk.current_uri"

    init(defaults: UserDefaults = .standard, parser: UniversalLinkParser = UniversalLinkParser()) {
        self.defaults = defaults
        self.parser = parser
    }

    func readInitial() -> DynamicLink? {
        guard let uriString = defaults.string(forKey: initialUriKey),
              let url = URL(string: uriString) else {
            return nil
        }
        return parser.parse(url: url)
    }

    func saveInitial(_ link: DynamicLink) {
        defaults.set(link.uri, forKey: initialUriKey)
    }

    func readCurrent() -> DynamicLink? {
        guard let uriString = defaults.string(forKey: currentUriKey),
              let url = URL(string: uriString) else {
            return nil
        }
        return parser.parse(url: url)
    }

    func saveCurrent(_ link: DynamicLink) {
        defaults.set(link.uri, forKey: currentUriKey)
    }
}
