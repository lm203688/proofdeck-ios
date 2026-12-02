//
//  LaunchHooksTests.swift
//  ProofDeckTests
//

import XCTest
@testable import ProofDeck

final class LaunchHooksTests: XCTestCase {

    func testEmptyArgumentsResolveToNilFalse() {
        let hooks = LaunchHooks.parse([])
        XCTAssertNil(hooks.openCard)
        XCTAssertNil(hooks.search)
        XCTAssertFalse(hooks.openNew)
    }

    func testOpenCardParsesValidUUID() {
        let id = UUID(uuidString: "B1B00001-0000-4000-8000-000000000001")!
        let hooks = LaunchHooks.parse(["-openCard=\(id.uuidString)"])
        XCTAssertEqual(hooks.openCard, id)
    }

    func testInvalidUUIDFallsBackToNil() {
        let hooks = LaunchHooks.parse(["-openCard=not-a-uuid"])
        XCTAssertNil(hooks.openCard)
    }

    func testSearchTermAndOpenNew() {
        let hooks = LaunchHooks.parse(["-search=wastewater", "-openNew=1"])
        XCTAssertEqual(hooks.search, "wastewater")
        XCTAssertTrue(hooks.openNew)
    }

    func testEmptySearchTermIsNil() {
        let hooks = LaunchHooks.parse(["-search="])
        XCTAssertNil(hooks.search)
    }

    func testUnknownArgumentsIgnored() {
        let hooks = LaunchHooks.parse(["-foo=bar", "-openNew=0"])
        XCTAssertNil(hooks.openCard)
        XCTAssertNil(hooks.search)
        XCTAssertFalse(hooks.openNew)
    }
}
