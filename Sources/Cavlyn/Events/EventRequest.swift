import Foundation

internal struct EventRequest: Sendable {
    let type: EventType
    let link: DynamicLink
    let installationId: String
    let eventName: String?
    let properties: [String: Any]
    let occurredAt: Date

    init(
        type: EventType,
        link: DynamicLink,
        installationId: String,
        eventName: String? = nil,
        properties: [String: Any] = [:],
        occurredAt: Date = Date()
    ) {
        self.type = type
        self.link = link
        self.installationId = installationId
        self.eventName = eventName
        self.properties = properties
        self.occurredAt = occurredAt
    }

    func toJSONDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "linkId": link.linkId.uuidString.lowercased(),
            "type": type.rawValue,
            "installId": installationId,
            "platform": "IOS",
            "occurredAt": ISO8601DateFormatter().string(from: occurredAt),
            "metadata": properties
        ]

        if let clickId = link.clickId {
            dict["clickId"] = clickId.uuidString.lowercased()
        }

        if type != .install {
            dict["eventName"] = eventName ?? type.rawValue.lowercased()
        }

        return dict
    }
}
