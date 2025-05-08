//
//  KeyThemesView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 08/04/2025.


import Foundation

struct KeyThemePost: Codable {
    var surah: String
    var posts: [KeyTheme]

    mutating func applySurahNameToThemes() {
        for index in posts.indices {
            posts[index].surahName = surah
        }
    }
}

struct KeyTheme: FavouritableItem, Codable, Identifiable, Hashable {
    var id: String
    var translation: String
    var categoryLabel: String
    var surahName: String

    var itemType: String { "theme" }

    enum CodingKeys: String, CodingKey {
        case id
        case translation = "text"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.translation = try container.decode(String.self, forKey: .translation)

        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.categoryLabel = "Key Themes & Messages"
        self.surahName = "" // Will be filled by the applySurahNameToThemes() emthod 
    }

    init(
        id: String = UUID().uuidString,
        translation: String,
        categoryLabel: String = "Key Themes & Messages",
        surahName: String = ""
    ) {
        self.id = id
        self.translation = translation
        self.categoryLabel = categoryLabel
        self.surahName = surahName
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: KeyTheme, rhs: KeyTheme) -> Bool {
        lhs.id == rhs.id
    }
}





