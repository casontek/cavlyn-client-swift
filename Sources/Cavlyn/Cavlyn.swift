import Foundation

/// Main entry point for the Cavlyn iOS SDK.
public final class Cavlyn: @unchecked Sendable {
    public static let shared = Cavlyn()

    private var configuration: CavlynConfiguration?
    private var repository: DeepLinkRepositoryProtocol
    private var parser: UniversalLinkParser
    private var dispatcher: EventDispatcher?
    private var installationId: String
    private var listeners: [UUID: @Sendable (DynamicLink) -> Void] = [:]
    /// A URL received before `configure` ran; processed as soon as the SDK is configured.
    private var pendingUrl: URL?
    /// An Apple Search Ads token fetched before any attribution link existed; sent once a link arrives.
    private var pendingAdServicesToken: String?
    private let lock = NSLock()

    private init() {
        self.parser = UniversalLinkParser()
        self.repository = UserDefaultsDeepLinkRepository(parser: parser)
        self.installationId = InstallationIdProvider.getOrCreate()
    }

    /// Initializes and configures the SDK with your workspace API credentials.
    /// Call this once on app launch (e.g. in AppDelegate or App init).
    public static func configure(with configuration: CavlynConfiguration) {
        shared.setup(configuration: configuration)
    }

    /// Convenience configuration method.
    public static func configure(apiKey: String, apiBaseUrl: String = "https://api.cavlyn.com") {
        configure(with: CavlynConfiguration(apiKey: apiKey, apiBaseUrl: apiBaseUrl))
    }

    private func setup(configuration: CavlynConfiguration) {
        lock.lock()
        guard self.configuration == nil else {
            lock.unlock()
            return
        }
        self.configuration = configuration
        let api = HttpEventApi(configuration: configuration)
        self.dispatcher = EventDispatcher(api: api)
        let buffered = pendingUrl
        pendingUrl = nil
        lock.unlock()

        // Capture Apple Search Ads AdServices token if available
        if let token = AppleSearchAdsTracker.shared.fetchAttributionToken() {
            recordAdServicesToken(token)
        }

        // Process a link that arrived before configure() (e.g. a cold-start Universal Link)
        if let url = buffered {
            handleUniversalLink(url)
        }
    }

    /// Handles incoming Universal Links (`NSUserActivity` with `.browsingWeb`) or custom scheme URLs.
    @discardableResult
    public func handleUniversalLink(_ url: URL?) -> DynamicLink? {
        guard let url = url, let link = parser.parse(url: url) else {
            return nil
        }

        lock.lock()
        guard let configuration = configuration else {
            // Not configured yet: keep the link and handle it once configure() runs.
            pendingUrl = url
            lock.unlock()
            return link
        }
        if repository.readInitial() == nil {
            repository.saveInitial(link)
            // Report initial install/open event
            dispatcher?.dispatch(EventRequest(
                type: .install,
                link: link,
                installationId: installationId
            ))
        }
        repository.saveCurrent(link)

        // Dispatch App Open event
        if configuration.enableAutoAppOpen {
            dispatcher?.dispatch(EventRequest(
                type: .appOpen,
                link: link,
                installationId: installationId
            ))
        }

        // Send an Apple Search Ads token that was waiting for an attribution link
        if let token = pendingAdServicesToken {
            pendingAdServicesToken = nil
            dispatcher?.dispatch(EventRequest(
                type: .conversion,
                link: link,
                installationId: installationId,
                eventName: "apple_search_ads_token",
                properties: ["adServicesToken": token]
            ))
        }

        let currentListeners = Array(listeners.values)
        lock.unlock()

        for listener in currentListeners {
            listener(link)
        }

        return link
    }

    /// Returns the very first verified attribution link this installation received.
    public func initialLink() -> DynamicLink? {
        lock.lock()
        defer { lock.unlock() }
        return repository.readInitial()
    }

    /// Returns the most recent attribution link received.
    public func currentLink() -> DynamicLink? {
        lock.lock()
        defer { lock.unlock() }
        return repository.readCurrent()
    }

    /// Subscribes a closure to be notified whenever a verified dynamic link opens the app.
    /// Returns a cancellation token UUID.
    @discardableResult
    public func subscribe(_ listener: @escaping @Sendable (DynamicLink) -> Void) -> UUID {
        lock.lock()
        defer { lock.unlock() }
        let id = UUID()
        listeners[id] = listener
        return id
    }

    /// Unsubscribes a listener by token.
    public func unsubscribe(token: UUID) {
        lock.lock()
        defer { lock.unlock() }
        listeners.removeValue(forKey: token)
    }

    /// Tracks a custom in-app conversion event (e.g. "purchase", "subscription_started").
    public func trackEvent(name: String, properties: [String: Any] = [:]) {
        // A blank name is ignored rather than crashing the host app.
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        lock.lock()
        defer { lock.unlock() }

        guard let link = repository.readCurrent() ?? repository.readInitial() else {
            // Cannot attribute event before an attribution context exists
            return
        }

        dispatcher?.dispatch(EventRequest(
            type: .conversion,
            link: link,
            installationId: installationId,
            eventName: name,
            properties: properties
        ))
    }

    /// Records an Apple Search Ads (ASA) AdServices token for keyword-level attribution.
    public func recordAdServicesToken(_ token: String) {
        lock.lock()
        defer { lock.unlock() }

        guard let link = repository.readCurrent() ?? repository.readInitial() else {
            // No attribution link yet: hold the token and send it when one arrives.
            pendingAdServicesToken = token
            return
        }

        dispatcher?.dispatch(EventRequest(
            type: .conversion,
            link: link,
            installationId: installationId,
            eventName: "apple_search_ads_token",
            properties: ["adServicesToken": token]
        ))
    }
}
