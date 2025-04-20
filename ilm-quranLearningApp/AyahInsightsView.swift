//
//  AyahInsightsView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 14/04/2025.
//
import SwiftUI
import Foundation

// MARK: - JSON Wrapper
struct AyahInsightPost: Codable {
    let surah: String
    let posts: [AyahInsight]
}

// MARK: - Ayah Insight Model
struct AyahInsight: Codable, Identifiable, Equatable, Hashable, FavouritableItem {
    var id: String
    let title: String
    let translation: String
    let surahName: String

    // MARK: - FavouritableItem Conformance
    var itemType: String { "ayah" }
    var categoryLabel: String { "Ayat Insight" }

    // MARK: - Coding Keys
    private enum CodingKeys: String, CodingKey {
        case title = "reference"
        case translation = "text"
    }

    // MARK: - Decoding
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.title = try container.decode(String.self, forKey: .title)
        self.translation = try container.decode(String.self, forKey: .translation)
        self.id = UUID().uuidString
        self.surahName = ""
    }

    // MARK: - Custom Init
    init(id: String = UUID().uuidString, title: String, translation: String, surahName: String) {
        self.id = id
        self.title = title
        self.translation = translation
        self.surahName = surahName
    }

    // MARK: - Equality
    static func == (lhs: AyahInsight, rhs: AyahInsight) -> Bool {
        lhs.title == rhs.title &&
        lhs.translation == rhs.translation &&
        lhs.surahName == rhs.surahName
    }
}


