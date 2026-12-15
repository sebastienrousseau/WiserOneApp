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

/// Device-class layout metrics supporting iOS, iPadOS, macOS, and WidgetKit surfaces.
public struct QuotePresentationMetrics: Codable, Equatable, Sendable {
    public let fontSize: Double
    public let horizontalPadding: Double
    public let maximumLines: Int

    public init(fontSize: Double, horizontalPadding: Double, maximumLines: Int) {
        self.fontSize = max(11, fontSize)
        self.horizontalPadding = max(4, horizontalPadding)
        self.maximumLines = max(1, maximumLines)
    }

    public static let widgetSmall = QuotePresentationMetrics(
        fontSize: 13,
        horizontalPadding: 12,
        maximumLines: 5
    )
    public static let widgetMedium = QuotePresentationMetrics(
        fontSize: 15,
        horizontalPadding: 16,
        maximumLines: 6
    )
    public static let compactMobile = QuotePresentationMetrics(
        fontSize: 18,
        horizontalPadding: 20,
        maximumLines: 12
    )
    public static let regular = QuotePresentationMetrics(
        fontSize: 22,
        horizontalPadding: 24,
        maximumLines: 16
    )

    /// Scales font size safely for Dynamic Type multipliers while preserving readability.
    public func scaled(by dynamicTypeScale: Double) -> QuotePresentationMetrics {
        let clamped = dynamicTypeScale.isFinite ? min(1.8, max(0.85, dynamicTypeScale)) : 1.0
        return QuotePresentationMetrics(
            fontSize: (fontSize * clamped).rounded(),
            horizontalPadding: horizontalPadding,
            maximumLines: maximumLines
        )
    }
}

/// Caches deterministic WidgetKit timeline entries keyed by UTC day and quote pool size.
public struct QuoteTimelineCache: Sendable {
    public struct Key: Equatable, Sendable {
        public let utcDay: Int
        public let poolCount: Int
        public let days: Int
    }

    public private(set) var cachedKey: Key?
    public private(set) var cachedEntries: [QuoteTimelineEntry] = []

    public init() {}

    /// Returns cached entries when UTC day, pool size, and horizon are unchanged.
    public mutating func resolve(
        at date: Date = Date(),
        quotes: [Quote],
        days: Int = 7
    ) -> [QuoteTimelineEntry] {
        let clampedDays = max(1, days)
        let key = Key(
            utcDay: UTCDay(date: date).gregorianOrdinal,
            poolCount: quotes.count,
            days: clampedDays
        )
        if cachedKey == key, !cachedEntries.isEmpty {
            return cachedEntries
        }
        let entries = QuoteTimelineBuilder.build(startingAt: date, days: clampedDays, quotes: quotes)
        cachedKey = key
        cachedEntries = entries
        return entries
    }

    /// Suggested WidgetKit `.after(date)` reload policy targeting the next UTC rollover.
    public static func nextRefreshDate(after date: Date = Date()) -> Date {
        QuoteSchedule.nextUTCRollover(after: date)
    }
}
#endif
