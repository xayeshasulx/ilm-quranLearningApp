//
//  SurahOverviewView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 14/04/2025.
//

import Foundation

struct SurahOverviewPost: Codable {
    let surah: String
    let posts: [SurahOverview]
}

struct SurahOverview: Codable, Identifiable, Equatable, Hashable, FavouritableItem {
    var id: String
    let translation: String
    var surahName: String
    var categoryLabel: String = "Surah Overview"
    var itemType: String { "overview" }

    private enum CodingKeys: String, CodingKey {
        case translation = "text"
    }

    init(id: String = UUID().uuidString, translation: String, surahName: String) {
        self.id = id
        self.translation = translation
        self.surahName = surahName
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.translation = try container.decode(String.self, forKey: .translation)
        self.id = UUID().uuidString
        self.surahName = "" // defaulted until injected by ViewModel
    }

    static func == (lhs: SurahOverview, rhs: SurahOverview) -> Bool {
        lhs.translation == rhs.translation
    }
}


