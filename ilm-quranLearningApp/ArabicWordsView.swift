//
//  ArabicWordsView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 15/04/2025.
//
import SwiftUI
import Foundation

struct ArabicWord: Codable, Identifiable, Hashable, FavouritableItem {
    var id: String
    let arabic: String
    let translation: String
    let transliteration: String
    let occurrences: String

    // FavouritableItem conformance
    var itemType: String { "arabic" }
    var categoryLabel: String { "Arabic Word" }
    var surahName: String { "" }

    private enum CodingKeys: String, CodingKey {
        case arabic, translation, transliteration, occurrences
    }

    // Custom decoder to generate `id` at decode-time
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.arabic = try container.decode(String.self, forKey: .arabic)
        self.translation = try container.decode(String.self, forKey: .translation)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.occurrences = try container.decode(String.self, forKey: .occurrences)
        self.id = UUID().uuidString
    }

    init(
        id: String = UUID().uuidString,
        arabic: String,
        translation: String,
        transliteration: String,
        occurrences: String
    ) {
        self.id = id
        self.arabic = arabic
        self.translation = translation
        self.transliteration = transliteration
        self.occurrences = occurrences
    }

    static func == (lhs: ArabicWord, rhs: ArabicWord) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

