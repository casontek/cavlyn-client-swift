import Foundation

/// Provides a stable, privacy-compliant installation identifier per app sandbox.
internal final class InstallationIdProvider {
    private static let userDefaultsKey = "com.cavlyn.sdk.installation_id"

    static func getOrCreate() -> String {
        if let existing = UserDefaults.standard.string(forKey: userDefaultsKey), !existing.isEmpty {
            return existing
        }
        let fresh = UUID().uuidString.lowercased()
        UserDefaults.standard.set(fresh, forKey: userDefaultsKey)
        return fresh
    }
}
