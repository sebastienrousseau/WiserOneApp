// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(Foundation)
import Foundation

/// Cross-platform model storing a quote payload.
public struct Quote: Decodable, Sendable {
    /// Position in the pool. The website selects by this, so it is what
    /// orders the corpus here too.
    public let id: Int?
    public let quoteText: String
    public let author: String
    public let dateAdded: String
    public let imageUrl: String

    private enum CodingKeys: String, CodingKey {
        case id
        case quoteText = "quote_text"
        case author
        case dateAdded = "date_added"
        case imageUrl = "image_url"
    }

    public init(id: Int?, quoteText: String, author: String, dateAdded: String, imageUrl: String) {
        self.id = id
        self.quoteText = quoteText
        self.author = author
        self.dateAdded = dateAdded
        self.imageUrl = imageUrl
    }

    public static let fallback = Quote(
        id: nil,
        quoteText: "Quote not found",
        author: "Author not found",
        dateAdded: "Date not found",
        imageUrl: "Image not found"
    )
}

/// Wrapper used for quote JSON decoding.
public struct Quotes: Decodable, Sendable {
    public let quotes: [Quote]

    public init(quotes: [Quote]) {
        self.quotes = quotes
    }
}
#endif
