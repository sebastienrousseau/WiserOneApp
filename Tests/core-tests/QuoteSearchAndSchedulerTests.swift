// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(Foundation)
import Foundation
@testable import WiserOneCore
import XCTest

final class QuoteSearchAndSchedulerTests: XCTestCase {
    func testSearchMatchesTextAuthorDiacriticsAndFavorites() {
        let quotes = [
            Quote(id: 1, quoteText: "Know thyself.", author: "Socrates", dateAdded: "2026-01-01", imageUrl: ""),
            Quote(id: 2, quoteText: "Carpe diem.", author: "Horace", dateAdded: "2026-01-02", imageUrl: ""),
            Quote(id: 3, quoteText: "Café philosophy is timeless.", author: "Camus", dateAdded: "2026-01-03", imageUrl: ""),
            Quote(id: nil, quoteText: "Unindexed thought.", author: "Anon", dateAdded: "2026-01-04", imageUrl: ""),
        ]

        XCTAssertEqual(QuoteSearch.filter(quotes, query: "   ").count, 4)
        XCTAssertEqual(QuoteSearch.filter(quotes, query: "socrates").compactMap(\.id), [1])
        XCTAssertEqual(QuoteSearch.filter(quotes, query: "cafe").compactMap(\.id), [3])
        XCTAssertEqual(
            QuoteSearch.filter(quotes, query: "", favoritesOnly: true, favoriteIDs: [2, 3]).compactMap(\.id),
            [2, 3]
        )
        XCTAssertEqual(
            QuoteSearch.filter(quotes, query: "carpe", favoritesOnly: true, favoriteIDs: [2]).compactMap(\.id),
            [2]
        )
        XCTAssertTrue(QuoteSearch.filter(quotes, query: "nonexistent").isEmpty)
    }

    func testNextUTCRolloverAndRemainingSeconds() {
        // 2026-01-01T12:00:00Z -> next rollover 2026-01-02T00:00:00Z (43_200s later)
        let midday = Date(timeIntervalSince1970: 1_767_268_800)
        let rollover = QuoteSchedule.nextUTCRollover(after: midday)
        XCTAssertEqual(rollover.timeIntervalSince1970, 1_767_312_000, accuracy: 0.001)
        XCTAssertEqual(QuoteSchedule.secondsUntilNextRollover(after: midday), 43_200, accuracy: 0.001)

        // Default parameter path
        XCTAssertGreaterThan(QuoteSchedule.secondsUntilNextRollover(), 0)
    }
}
#endif
