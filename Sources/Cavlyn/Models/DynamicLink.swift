import Foundation

/// A verified deep-link payload extracted from an Apple Universal Link or custom URL scheme.
public struct DynamicLink: Equatable, Sendable {
    public let uri: String
    public let linkId: UUID
    public let clickId: UUID?
    public let parameters: [String: String]

    public init(uri: String, linkId: UUID, clickId: UUID? = nil, parameters: [String: String] = [:]) {
        self.uri = uri
        self.linkId = linkId
        self.clickId = clickId
        self.parameters = parameters
    }

    public var parsedURL: URL? {
        return URL(string: uri)
    }

    public func toDictionary() -> [String: Any?] {
        return [
            "uri": uri,
            "linkId": linkId.uuidString.lowercased(),
            "clickId": clickId?.uuidString.lowercased(),
            "parameters": parameters
        ]
    }
}
