//
//  FavoritesStore.swift
//  Ilm-quranLearning
//
//  Created by Ayesha Suleman on 17/04/2025.
//
import SwiftUI
import FirebaseFirestore
import FirebaseAuth

// Protocol

protocol FavouritableItem: Identifiable, Hashable, Codable {
    var id: String { get }
    var translation: String { get }
    var itemType: String { get }
    var categoryLabel: String { get }
    var surahName: String { get }
}

//  Folder
struct FavouriteThemeFolder: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var items: [any FavouritableItem]

    static func == (lhs: FavouriteThemeFolder, rhs: FavouriteThemeFolder) -> Bool {
        lhs.id == rhs.id
    }
}

// - Store
class FavouritesStore: ObservableObject {
    @Published var favFolders: [FavouriteThemeFolder] = []
    private let db = Firestore.firestore()

    init() {
        loadFoldersFromFirestore()
    }

    //  Public Methods

    func toggleFavourite(_ item: any FavouritableItem, to folderName: String) {
        let name = folderName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }

        if let index = favFolders.firstIndex(where: { $0.name == name }) {
            if let existing = favFolders[index].items.firstIndex(where: { $0.id == item.id && $0.itemType == item.itemType }) {
                favFolders[index].items.remove(at: existing)
            } else {
                favFolders[index].items.append(item)
            }
            saveFolderToFirestore(favFolders[index])
        } else {
            let newFolder = FavouriteThemeFolder(name: name, items: [item])
            favFolders.append(newFolder)
            saveFolderToFirestore(newFolder)
        }
    }

    func isFavourited(_ item: any FavouritableItem) -> Bool {
        favFolders.contains {
            $0.items.contains { $0.id == item.id && $0.itemType == item.itemType }
        }
    }

    func removeFromFavourites(_ item: any FavouritableItem) {
        for index in favFolders.indices {
            if favFolders[index].items.contains(where: { $0.id == item.id && $0.itemType == item.itemType }) {
                favFolders[index].items.removeAll(where: { $0.id == item.id && $0.itemType == item.itemType })
                if favFolders[index].items.isEmpty {
                    deleteFolder(favFolders[index])
                } else {
                    saveFolderToFirestore(favFolders[index])
                }
                break
            }
        }
    }

    func renameFolder(at index: Int, to newName: String) {
        guard index >= 0 && index < favFolders.count else { return }
        let oldFolder = favFolders[index]
        let updatedFolder = FavouriteThemeFolder(name: newName, items: oldFolder.items)
        // remove old folder from Firestore
        deleteFolder(oldFolder)
        // replace folder
        favFolders[index] = updatedFolder
        // save updated folder
        saveFolderToFirestore(updatedFolder)
    }



    func deleteFolder(_ folder: FavouriteThemeFolder) {
        favFolders.removeAll { $0 == folder }
        guard let uid = Auth.auth().currentUser?.uid else { return }
        db.collection("favourites")
            .whereField("uid", isEqualTo: uid)
            .whereField("name", isEqualTo: folder.name)
            .getDocuments { snapshot, _ in
                snapshot?.documents.forEach {
                    self.db.collection("favourites").document($0.documentID).delete()
                }
            }
        }

    // Firestore

    private func saveFolderToFirestore(_ folder: FavouriteThemeFolder) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let items = folder.items.map { item -> [String: Any] in
            var data: [String: Any] = [
                "id": item.id,
                "translation": item.translation,
                "type": item.itemType,
                "categoryLabel": item.categoryLabel,
                "surahName": item.surahName,
                "addedAt": Timestamp(date: Date())
            ]

            if let verse = item as? KeyVerse {
                data["title"] = verse.title
                data["arabic"] = verse.arabic
                data["transliteration"] = verse.transliteration
            }

            if let insight = item as? AyahInsight {
                data["title"] = insight.title
            }

            if let word = item as? ArabicWord {
                data["arabic"] = word.arabic
                data["translation"] = word.translation
                data["transliteration"] = word.transliteration
                data["occurrences"] = word.occurrences
            }

            if let supp = item as? QuranicSupplication {
                data["title"] = supp.reference
                data["arabic"] = supp.arabic
                data["transliteration"] = supp.transliteration
                data["notes"] = supp.notes
            }

            return data
        }

        let payload: [String: Any] = [
            "uid": uid,
            "name": folder.name,
            "createdAt": Timestamp(date: Date()),
            "items": items
        ]

        db.collection("favourites")
            .whereField("uid", isEqualTo: uid)
            .whereField("name", isEqualTo: folder.name)
            .getDocuments { snapshot, _ in
                if let doc = snapshot?.documents.first {
                    self.db.collection("favourites").document(doc.documentID).setData(payload) { _ in
                        self.loadFoldersFromFirestore()
                    }
                } else {
                    self.db.collection("favourites").addDocument(data: payload) { _ in
                        self.loadFoldersFromFirestore()
                    }
                }
            }
    }


    func loadFoldersFromFirestore() {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("favourites")
            .whereField("uid", isEqualTo: uid)
            .order(by: "createdAt", descending: true) // Order by newest first
            .getDocuments { snapshot, _ in
                guard let docs = snapshot?.documents else { return }

                var loadedFolders: [FavouriteThemeFolder] = []

                for doc in docs {
                    let data = doc.data()
                    let name = data["name"] as? String ?? "Unnamed Folder"
                    let rawItems = data["items"] as? [[String: Any]] ?? []

                    var items: [any FavouritableItem] = []

                    for itemData in rawItems {
                        guard let id = itemData["id"] as? String,
                              let translation = itemData["translation"] as? String,
                              let type = itemData["type"] as? String else { continue }

                        let category = itemData["categoryLabel"] as? String ?? ""
                        let surah = itemData["surahName"] as? String ?? ""

                        let favouritable: (any FavouritableItem)?

                        switch type {
                        case "theme":
                            favouritable = KeyTheme(id: id, translation: translation, categoryLabel: category, surahName: surah)
                        case "verse":
                            favouritable = KeyVerse(
                                id: id,
                                title: itemData["title"] as? String ?? "—",
                                arabic: itemData["arabic"] as? String ?? "—",
                                transliteration: itemData["transliteration"] as? String ?? "—",
                                translation: translation,
                                categoryLabel: category,
                                surahName: surah
                            )
                        case "overview":
                            favouritable = SurahOverview(id: id, translation: translation, surahName: surah)
                        case "ayah":
                            favouritable = AyahInsight(id: id, title: itemData["title"] as? String ?? "—", translation: translation, surahName: surah)
                        case "arabic":
                            favouritable = ArabicWord(
                                id: id,
                                arabic: itemData["arabic"] as? String ?? "—",
                                translation: translation,
                                transliteration: itemData["transliteration"] as? String ?? "—",
                                occurrences: itemData["occurrences"] as? String ?? "—"
                            )
                        case "supplication":
                            favouritable = QuranicSupplication(
                                id: id,
                                reference: itemData["title"] as? String ?? "—",
                                arabic: itemData["arabic"] as? String ?? "—",
                                transliteration: itemData["transliteration"] as? String ?? "—",
                                translation: translation,
                                notes: itemData["notes"] as? String ?? ""
                            )
                        default:
                            favouritable = nil
                        }

                        if let item = favouritable {
                            items.append(item)
                        }
                    }

                    let folder = FavouriteThemeFolder(name: name, items: items)
                    loadedFolders.append(folder)
                }

                DispatchQueue.main.async {
                    self.favFolders = loadedFolders
                }
            }
    }
}








