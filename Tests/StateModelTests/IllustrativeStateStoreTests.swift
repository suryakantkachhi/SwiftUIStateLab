import XCTest
import StateModel

final class IllustrativeStateStoreTests: XCTestCase {
    func testStableIdentityRetainsValueDespiteNewSeed() {
        var store = IllustrativeStateStore<String, Int>()
        XCTAssertEqual(store.value(for: "counter", initial: 2), 2)
        store.set(9, for: "counter")
        XCTAssertEqual(store.value(for: "counter", initial: 4), 9)
    }

    func testDifferentIdentityUsesNewSeed() {
        var store = IllustrativeStateStore<String, Int>()
        store.set(8, for: "first")
        XCTAssertEqual(store.value(for: "second", initial: 3), 3)
        XCTAssertEqual(store.value(for: "first", initial: 0), 8)
    }

    func testRemoveEndsIllustrativeLifetime() {
        var store = IllustrativeStateStore<String, Int>()
        store.set(10, for: "counter")
        store.remove("counter")
        XCTAssertEqual(store.value(for: "counter", initial: 5), 5)
    }

    func testInitialExpressionRunsOnlyForMissingIdentity() {
        var store = IllustrativeStateStore<String, Int>()
        var calls = 0
        func initialize() -> Int {
            calls += 1
            return 7
        }
        XCTAssertEqual(store.value(for: "key", initial: initialize()), 7)
        XCTAssertEqual(store.value(for: "key", initial: initialize()), 7)
        XCTAssertEqual(calls, 1)
    }
}
