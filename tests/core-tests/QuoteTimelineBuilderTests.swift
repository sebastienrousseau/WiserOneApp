// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(Foundation)
import Foundation
@testable import WiserOneCore
import XCTest

final class QuoteTimelineBuilderTests: XCTestCase {
    func testBuildsMultiDayUTCTimelineAndWrapsPool() {
        let quotes = [
            Quote(id: 1, quoteText: "One", author: "A", dateAdded: "2026-01-01", imageUrl: ""),
            Quote(id: 2, quoteText: "Two", author: "B", dateAdded: "2026-01-02", imageUrl: ""),
        ]
        // 2026-01-01T12:00:00Z
        let start = Date(timeIntervalSince1970: 1_767_268_800)
        let entries = QuoteTimelineBuilder.build(startingAt: start, days: 3, quotes: quotes)

        XCTAssertEqual(entries.count, 3)
        XCTAssertEqual(entries[0].date, start)
        XCTAssertEqual(entries[1].date.timeIntervalSince1970, 1_767_312_000, accuracy: 0.001)
        XCTAssertEqual(entries[2].date.timeIntervalSince1970, 1_767_398_400, accuracy: 0.001)
        XCTAssertEqual(entries[0].quote.quoteText, entries[2].quote.quoteText)
        XCTAssertEqual(entries[0], entries[0])
    }

    func testEmptyPoolUsesFallbackAndClampsDayCount() {
        let entries = QuoteTimelineBuilder.build(days: 0, quotes: [])
        XCTAssertEqual(entries.count, 1)
        XCTAssertNil(entries[0].quoteIndex)
        XCTAssertEqual(entries[0].quote.quoteText, Quote.fallback.quoteText)
    }

    func testTimelineCacheReusesEntriesWithinSameUTCDayAndInvalidatesOnRollover() {
        let quotes = [
            Quote(id: 1, quoteText: "One", author: "A", dateAdded: "2026-01-01", imageUrl: ""),
            Quote(id: 2, quoteText: "Two", author: "B", dateAdded: "2026-01-02", imageUrl: ""),
        ]
        var cache = QuoteTimelineCache()
        let morning = Date(timeIntervalSince1970: 1_767_268_800)  // 2026-01-01T12:00:00Z
        let evening = Date(timeIntervalSince1970: 1_767_290_400)  // 2026-01-01T18:00:00Z
        let nextDay = Date(timeIntervalSince1970: 1_767_355_200)  // 2026-01-02T12:00:00Z

        let first = cache.resolve(at: morning, quotes: quotes, days: 3)
        let second = cache.resolve(at: evening, quotes: quotes, days: 3)
        XCTAssertEqual(first, second)

        let rolled = cache.resolve(at: nextDay, quotes: quotes, days: 3)
        XCTAssertNotEqual(first[0].dayNumber, rolled[0].dayNumber)
        XCTAssertGreaterThan(QuoteTimelineCache.nextRefreshDate(after: morning), morning)
    }

    func testPresentationMetricsScaleSafely() {
        let scaled = QuotePresentationMetrics.compactMobile.scaled(by: 1.5)
        XCTAssertEqual(scaled.fontSize, 27)
        XCTAssertEqual(
            QuotePresentationMetrics.widgetSmall.scaled(by: .nan).fontSize,
            QuotePresentationMetrics.widgetSmall.fontSize
        )
        XCTAssertEqual(QuotePresentationMetrics.widgetMedium.maximumLines, 6)
        XCTAssertEqual(QuotePresentationMetrics.regular.horizontalPadding, 24)
    }
}
#endif
