// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(Foundation)
import Foundation
import SwiftCore

/// Cross-platform quote timeline entry ready to wrap in WidgetKit `TimelineEntry`
/// on iOS, iPadOS, macOS, and watchOS without coupling `WiserOneCore` to Apple UI frameworks.
public struct QuoteTimelineEntry: Equatable, Sendable {
    public let date: Date
    public let dayNumber: Int
    public let quoteIndex: Int?
    public let quote: Quote

    public init(date: Date, dayNumber: Int, quoteIndex: Int?, quote: Quote) {
        self.date = date
        self.dayNumber = dayNumber
        self.quoteIndex = quoteIndex
        self.quote = quote
    }

    public static func == (lhs: QuoteTimelineEntry, rhs: QuoteTimelineEntry) -> Bool {
        lhs.date == rhs.date
            && lhs.dayNumber == rhs.dayNumber
            && lhs.quoteIndex == rhs.quoteIndex
            && lhs.quote.id == rhs.quote.id
            && lhs.quote.quoteText == rhs.quote.quoteText
            && lhs.quote.author == rhs.quote.author
    }
}

/// Generates deterministic midnight-UTC widget timeline entries across multiple days.
public enum QuoteTimelineBuilder {
    public static func build(
        startingAt startDate: Date = Date(),
        days: Int = 7,
        quotes: [Quote]
    ) -> [QuoteTimelineEntry] {
        let count = max(1, days)
        var entries: [QuoteTimelineEntry] = []
        entries.reserveCapacity(count)

        var currentDate = startDate
        for offset in 0..<count {
            let day = UTCDay(date: currentDate).gregorianOrdinal
            let index = QuoteRotation.index(forDayNumber: day, poolSize: quotes.count)
            let quote = index.map { quotes[$0] } ?? .fallback
            entries.append(
                QuoteTimelineEntry(
                    date: currentDate,
                    dayNumber: day,
                    quoteIndex: index,
                    quote: quote
                )
            )
            if offset + 1 < count {
                currentDate = QuoteSchedule.nextUTCRollover(after: currentDate)
            }
        }
        return entries
    }
}
#endif
