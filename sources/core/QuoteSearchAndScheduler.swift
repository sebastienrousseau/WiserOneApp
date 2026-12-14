// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(Foundation)
import Foundation
import SwiftCore

/// Pure-Swift, cross-platform quote search and filtering for macOS, iOS, iPadOS, and watchOS.
public enum QuoteSearch {
    /// Filters `quotes` by case- and diacritic-insensitive substring match against
    /// `quoteText` or `author`, optionally restricted to `favoriteIDs`.
    public static func filter(
        _ quotes: [Quote],
        query: String,
        favoritesOnly: Bool = false,
        favoriteIDs: Set<Int> = []
    ) -> [Quote] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return quotes.filter { quote in
            if favoritesOnly {
                guard let id = quote.id, favoriteIDs.contains(id) else {
                    return false
                }
            }
            if trimmed.isEmpty {
                return true
            }
            let textMatch = quote.quoteText.range(
                of: trimmed,
                options: [.caseInsensitive, .diacriticInsensitive]
            ) != nil
            let authorMatch = quote.author.range(
                of: trimmed,
                options: [.caseInsensitive, .diacriticInsensitive]
            ) != nil
            return textMatch || authorMatch
        }
    }
}

/// Pure-Swift UTC rollover schedule helpers for WidgetKit timelines and daily refresh.
public enum QuoteSchedule {
    private static let secondsPerDay: TimeInterval = 86_400

    /// Returns the exact next midnight UTC instant strictly after `date`.
    public static func nextUTCRollover(after date: Date = Date()) -> Date {
        let nextDay = UTCDay(date: date).advanced(by: 1)
        let daysSinceEpoch = nextDay.rawValue
        return Date(timeIntervalSince1970: TimeInterval(daysSinceEpoch) * secondsPerDay)
    }

    /// Remaining seconds until the next midnight UTC rollover strictly after `date`.
    public static func secondsUntilNextRollover(after date: Date = Date()) -> TimeInterval {
        max(0, nextUTCRollover(after: date).timeIntervalSince(date))
    }
}
#endif
