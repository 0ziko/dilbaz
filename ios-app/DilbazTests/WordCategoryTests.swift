import XCTest
@testable import Dilbaz

final class WordCategoryTests: XCTestCase {
    func testAllCasesCount() {
        XCTAssertEqual(WordCategory.allCases.count, 5)
    }

    func testRawValuesMatchWordDbCategoryKeys() {
        let expectedKeys: Set<String> = ["hayvanlar", "bitkiler", "mutfak_gerecleri", "el_aletleri", "renkler"]
        let actualKeys = Set(WordCategory.allCases.map(\.rawValue))
        XCTAssertEqual(actualKeys, expectedKeys)
    }

    func testEachCategoryHasNonEmptyDisplayNameIconAndEmoji() {
        for category in WordCategory.allCases {
            XCTAssertFalse(category.displayName.isEmpty)
            XCTAssertFalse(category.iconName.isEmpty)
            XCTAssertFalse(category.emoji.isEmpty)
        }
    }
}
