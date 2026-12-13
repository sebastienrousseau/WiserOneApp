// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation
import XCTest
@testable import WiserOneCore

/// Deterministic stress/fuzz tests for `QuoteRotation` invariants.
final class FuzzQuoteRotationTests: XCTestCase {
    func testDayNumberIsMonotonicAcrossTenYears() {
        var previous = QuoteRotation.dayNumber(for: Date(timeIntervalSince1970: 0))
        XCTAssertEqual(previous, QuoteRotation.unixEpochOrdinal)

        for dayOffset in 1..<3_650 {
            let timestamp = TimeInterval(dayOffset * 86_400)
            let start = QuoteRotation.dayNumber(for: Date(timeIntervalSince1970: timestamp))
            let end = QuoteRotation.dayNumber(for: Date(timeIntervalSince1970: timestamp + 86_399))
            XCTAssertEqual(start, end)
            XCTAssertGreaterThan(start, previous)
            previous = start
        }
    }
}
