//
//  KeyVersesViewModel.swift
//  Ilm
//
//  Created by Ayesha Suleman on 10/04/2025.
//
import SwiftUI
import Foundation

class KeyVersesViewModel: ObservableObject {
    @Published var allSurahs: [SurahPosts] = []

    init() {
        loadKeyVerses()
    }

    func loadKeyVerses() {
        guard let url = Bundle.main.url(forResource: "key_verses", withExtension: "json") else {
            print(" JSON file not found.")
            return
        }
        do {
            let data = try Data(contentsOf: url) // loads file into memory
            var decodedData = try JSONDecoder().decode([SurahPosts].self, from: data)

            // Add the surah name into each post
            for index in decodedData.indices {
                decodedData[index].applySurahNameToPosts()
            }

            self.allSurahs = decodedData
        } catch {
            print("Error loading JSON: \(error)")
        }
    }

    var surahNames: [String] {
        allSurahs.map { $0.surah }
    }

    func verses(for surah: String) -> [KeyVerse] {
        allSurahs.first(where: { $0.surah == surah })?.posts ?? []
    }
}
