// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(Foundation)
import Foundation
import SwiftCore

/// Pure-Swift, cross-platform quote favorites, bounded history, and daily reading streak.
///
/// Reuses `SwiftCore.DailyStreak` and `SwiftCore.UTCDay` so macOS, iOS, iPadOS, watchOS,
/// and WidgetKit targets share identical persistence state without UI dependencies.
public struct QuoteJournal: Codable, Equatable, Sendable {
    public let maxHistory: Int
    public private(set) var favorites: Set<Int>
    public private(set) var recentHistory: [Int]
    public private(set) var streak: DailyStreak

    public init(
        maxHistory: Int = 50,
        favorites: Set<Int> = [],
        recentHistory: [Int] = [],
        streak: DailyStreak = DailyStreak()
    ) {
        self.maxHistory = maxHistory > 0 ? maxHistory : 1
        self.favorites = favorites
        self.recentHistory = Array(recentHistory.prefix(self.maxHistory))
        self.streak = streak
    }

    /// Records that `quoteID` was viewed on `date`, updating history (most-recent-first)
    /// and advancing the UTC daily reading streak.
    public mutating func recordView(quoteID: Int, on date: Date = Date()) {
        recentHistory.removeAll { $0 == quoteID }
        recentHistory.insert(quoteID, at: 0)
        if recentHistory.count > maxHistory {
            recentHistory.removeLast(recentHistory.count - maxHistory)
        }
        streak.record(day: UTCDay(date: date))
    }

    /// Toggles `quoteID` in `favorites` and returns `true` when it is now favorited.
    @discardableResult
    public mutating func toggleFavorite(quoteID: Int) -> Bool {
        if favorites.contains(quoteID) {
            favorites.remove(quoteID)
            return false
        }
        favorites.insert(quoteID)
        return true
    }

    /// Returns whether `quoteID` is currently marked as a favorite.
    public func isFavorite(quoteID: Int) -> Bool {
        favorites.contains(quoteID)
    }
}
#endif
