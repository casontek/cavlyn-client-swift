import Foundation

/// Parses incoming Universal Links and custom URL schemes carrying backend-issued attribution tokens.
public struct UniversalLinkParser: Sendable {
    private static let linkIdKeys: Set<String> = ["linkId", "link_id"]
    private static let clickIdKeys: Set<String> = ["clickId", "click_id"]

    public init() {}

    public func parse(url: URL?) -> DynamicLink? {
        guard let url = url,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
              let queryItems = components.queryItems else {
            return nil
        }

        var paramMap: [String: String] = [:]
        var linkIdUUID: UUID?
        var clickIdUUID: UUID?

        for item in queryItems {
            let key = item.name
            let value = item.value ?? ""

            if Self.linkIdKeys.contains(key) {
                if linkIdUUID == nil { linkIdUUID = UUID(uuidString: value) }
            } else if Self.clickIdKeys.contains(key) {
                if clickIdUUID == nil { clickIdUUID = UUID(uuidString: value) }
            } else {
                paramMap[key] = value
            }
        }

        guard let linkId = linkIdUUID else {
            return nil
        }

        return DynamicLink(
            uri: url.absoluteString,
            linkId: linkId,
            clickId: clickIdUUID,
            parameters: paramMap
        )
    }
}
