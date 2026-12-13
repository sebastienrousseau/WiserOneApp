// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import XCTest
@testable import WiserOneCore

final class QuoteModelsTests: XCTestCase {
    func testQuoteAndQuotesInitAndFallback() {
        let quote = Quote(
            id: 1,
            quoteText: "Simplicity is prerequisite for reliability.",
            author: "Edsger Dijkstra",
            dateAdded: "2026-12-13",
            imageUrl: "https://example.com/quote.png"
        )
        let wrapper = Quotes(quotes: [quote, .fallback])
        XCTAssertEqual(wrapper.quotes.count, 2)
        XCTAssertEqual(wrapper.quotes[0].id, 1)
        XCTAssertNil(Quote.fallback.id)
    }
}
