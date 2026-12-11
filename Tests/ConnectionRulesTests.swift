import XCTest
@testable import MUSIX

final class ConnectionRulesTests: XCTestCase {
    func testLocalWinsWhenBothRespond() {
        XCTAssertEqual(ConnectionRules.decide(localReachable: true, vpnReachable: true), .local)
    }

    func testVpnWhenOnlyVpnResponds() {
        XCTAssertEqual(ConnectionRules.decide(localReachable: false, vpnReachable: true), .vpn)
    }

    func testNoneWhenNothingResponds() {
        XCTAssertNil(ConnectionRules.decide(localReachable: false, vpnReachable: false))
    }

    func testRetryBackoff() {
        XCTAssertEqual((0...5).map { ConnectionRules.retryDelaySeconds($0) }, [1, 2, 4, 8, 15, 15])
    }

    func testNormalizeAddsSchemeAndKeepsPort() {
        XCTAssertEqual(ConnectionRules.normalizeUrl("192.0.2.10:1972"), "http://192.0.2.10:1972")
    }

    func testNormalizeDropsPathAndKeepsHttps() {
        XCTAssertEqual(ConnectionRules.normalizeUrl(" https://musix.example/app/ "), "https://musix.example")
    }

    func testNormalizeRejectsGarbage() {
        XCTAssertNil(ConnectionRules.normalizeUrl(""))
        XCTAssertNil(ConnectionRules.normalizeUrl("ftp://host"))
        XCTAssertNil(ConnectionRules.normalizeUrl("http://"))
    }
}
