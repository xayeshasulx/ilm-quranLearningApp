//
//  KeyVerses.swift
//  Ilm
//
//  Created by Ayesha Suleman on 08/04/2025.
//
import Foundation

// Used to decode each surah section from JSON
struct SurahPosts: Codable {
    let surah: String
    var posts: [KeyVerse]

    // Inject surah name into each KeyVerse
    mutating func applySurahNameToPosts() {
        for index in posts.indices {
            posts[index].surahName = surah
        }
    }
}

// Conforms to FavouritableItem for storing in folders
struct KeyVerse: FavouritableItem, Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var arabic: String
    var transliteration: String
    var translation: String
    var categoryLabel: String
    var surahName: String

    var itemType: String { "verse" }

    enum CodingKeys: String, CodingKey {
        case id, title, arabic, transliteration, translation
    }

    init(
        id: String = UUID().uuidString,
        title: String,
        arabic: String,
        transliteration: String,
        translation: String,
        categoryLabel: String = "Key Verses",
        surahName: String = ""
    ) {
        self.id = id
        self.title = title
        self.arabic = arabic
        self.transliteration = transliteration
        self.translation = translation
        self.categoryLabel = categoryLabel
        self.surahName = surahName
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        self.title = try container.decode(String.self, forKey: .title)
        self.arabic = try container.decode(String.self, forKey: .arabic)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.translation = try container.decode(String.self, forKey: .translation)

        self.categoryLabel = "Key Verses"
        self.surahName = "" // To be injected via applySurahNameToPosts()
    }

    static func == (lhs: KeyVerse, rhs: KeyVerse) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}




