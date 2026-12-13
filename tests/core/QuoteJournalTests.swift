// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(Foundation)
import Foundation
@testable import WiserOneCore
import XCTest

final class QuoteJournalTests: XCTestCase {
    func testFavoritesToggleAndQuery() {
        var journal = QuoteJournal()
        XCTAssertFalse(journal.isFavorite(quoteID: 1))
        XCTAssertTrue(journal.toggleFavorite(quoteID: 1))
        XCTAssertTrue(journal.isFavorite(quoteID: 1))
        XCTAssertFalse(journal.toggleFavorite(quoteID: 1))
        XCTAssertFalse(journal.isFavorite(quoteID: 1))
    }

    func testHistoryDeduplicatesBoundsAndUpdatesStreak() {
        var journal = QuoteJournal(maxHistory: 2)
        let day1 = Date(timeIntervalSince1970: 1_700_000_000)
        let day2 = day1.addingTimeInterval(86_400)

        journal.recordView(quoteID: 10, on: day1)
        journal.recordView(quoteID: 20, on: day1)
        journal.recordView(quoteID: 10, on: day2)
        XCTAssertEqual(journal.recentHistory, [10, 20])
        XCTAssertEqual(journal.streak.currentStreak, 2)

        journal.recordView(quoteID: 30, on: day2)
        XCTAssertEqual(journal.recentHistory, [30, 10])
        XCTAssertEqual(journal.streak.currentStreak, 2)

        let fallback = QuoteJournal(maxHistory: 0)
        XCTAssertEqual(fallback.maxHistory, 1)
    }

    func testCodableRoundTrip() throws {
        var journal = QuoteJournal(maxHistory: 5)
        journal.toggleFavorite(quoteID: 7)
        journal.recordView(quoteID: 7, on: Date(timeIntervalSince1970: 1_700_000_000))

        let data = try JSONEncoder().encode(journal)
        let decoded = try JSONDecoder().decode(QuoteJournal.self, from: data)
        XCTAssertEqual(decoded, journal)
    }
}
#endif
