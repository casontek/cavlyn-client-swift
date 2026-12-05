import XCTest
@testable import Cavlyn

final class EventRequestTests: XCTestCase {
    private let link = DynamicLink(
        uri: "https://go.example.com/p?linkId=70c91e84-afb4-4fcd-a6cb-943fbfb8423a",
        linkId: UUID(uuidString: "70C91E84-AFB4-4FCD-A6CB-943FBFB8423A")!,
        clickId: UUID(uuidString: "24F21107-8AF2-4C68-BA28-161B664562A9")!
    )

    func testConversionPayload() {
        let json = EventRequest(
            type: .conversion, link: link, installationId: "inst-1",
            eventName: "purchase", properties: ["amount": 9.5]
        ).toJSONDictionary()

        XCTAssertEqual(json["linkId"] as? String, "70c91e84-afb4-4fcd-a6cb-943fbfb8423a")
        XCTAssertEqual(json["clickId"] as? String, "24f21107-8af2-4c68-ba28-161b664562a9")
        XCTAssertEqual(json["type"] as? String, "CONVERSION")
        XCTAssertEqual(json["eventName"] as? String, "purchase")
        XCTAssertEqual(json["installId"] as? String, "inst-1")
        XCTAssertEqual(json["platform"] as? String, "IOS")
        XCTAssertEqual((json["metadata"] as? [String: Any])?["amount"] as? Double, 9.5)
    }

    func testInstallPayloadOmitsEventName() {
        let json = EventRequest(type: .install, link: link, installationId: "inst-1").toJSONDictionary()
        XCTAssertEqual(json["type"] as? String, "INSTALL")
        XCTAssertNil(json["eventName"])
    }

    func testConfigurationTrimsTrailingSlash() {
        let config = CavlynConfiguration(apiKey: "k", apiBaseUrl: "https://api.test///")
        XCTAssertEqual(config.apiBaseUrl, "https://api.test")
    }
}
