import Foundation

#if canImport(AdServices)
import AdServices
#endif

/// Handles Apple Search Ads AdServices attribution token acquisition on iOS 14.3+ without requiring ATT consent prompts.
public final class AppleSearchAdsTracker: @unchecked Sendable {
    public static let shared = AppleSearchAdsTracker()

    private init() {}

    /// Retrieves the Apple Search Ads attribution token if supported on this OS version.
    public func fetchAttributionToken() -> String? {
        #if canImport(AdServices)
        if #available(iOS 14.3, macOS 11.1, *) {
            do {
                let token = try AAAttribution.attributionToken()
                return token
            } catch {
                return nil
            }
        }
        #endif
        return nil
    }
}
