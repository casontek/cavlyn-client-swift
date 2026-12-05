import XCTest
@testable import Cavlyn

final class UniversalLinkParserTests: XCTestCase {
    private var parser: UniversalLinkParser!

    override func setUp() {
        super.setUp()
        parser = UniversalLinkParser()
    }

    func testParseValidUniversalLink() {
        let testUrl = URL(string: "https://go.example.com/promo?linkId=70c91e84-afb4-4fcd-a6cb-943fbfb8423a&clickId=24f21107-8af2-4c68-ba28-161b664562a9&utm_source=meta&promo=SAVE20")!
        let link = parser.parse(url: testUrl)

        XCTAssertNotNil(link)
        XCTAssertEqual(link?.linkId.uuidString.lowercased(), "70c91e84-afb4-4fcd-a6cb-943fbfb8423a")
        XCTAssertEqual(link?.clickId?.uuidString.lowercased(), "24f21107-8af2-4c68-ba28-161b664562a9")
        XCTAssertEqual(link?.parameters["utm_source"], "meta")
        XCTAssertEqual(link?.parameters["promo"], "SAVE20")
    }

    func testParseMissingLinkIdReturnsNil() {
        let testUrl = URL(string: "https://go.example.com/promo?utm_source=google")!
        let link = parser.parse(url: testUrl)

        XCTAssertNil(link)
    }

    func testParseMalformedLinkIdReturnsNil() {
        let testUrl = URL(string: "https://go.example.com/promo?linkId=not-a-valid-uuid")!
        let link = parser.parse(url: testUrl)

        XCTAssertNil(link)
    }
}
