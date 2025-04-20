//
//  QuranicSupplicationsView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 15/04/2025.
//
import SwiftUI
import Foundation

struct QuranicSupplication: Codable, Hashable, FavouritableItem, Identifiable {
    var id: String
    let reference: String
    let arabic: String
    let transliteration: String
    let translation: String
    let notes: String

    // MARK: - FavouritableItem Conformance
    var itemType: String { "supplication" }
    var categoryLabel: String { "Quranic Supplications" }
    var surahName: String { "" }

    // MARK: - Init
    init(
        id: String = UUID().uuidString,
        reference: String,
        arabic: String,
        transliteration: String,
        translation: String,
        notes: String
    ) {
        self.id = id
        self.reference = reference
        self.arabic = arabic
        self.transliteration = transliteration
        self.translation = translation
        self.notes = notes
    }

    // MARK: - Manual decoding to allow missing `id` in JSON
    enum CodingKeys: String, CodingKey {
        case reference, arabic, transliteration, translation, notes
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = UUID().uuidString
        self.reference = try container.decode(String.self, forKey: .reference)
        self.arabic = try container.decode(String.self, forKey: .arabic)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.translation = try container.decode(String.self, forKey: .translation)
        self.notes = try container.decode(String.self, forKey: .notes)
    }

    // MARK: - Equality & Hash
    static func == (lhs: QuranicSupplication, rhs: QuranicSupplication) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

