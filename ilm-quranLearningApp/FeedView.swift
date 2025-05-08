//
//  FeedView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 23/03/2025.
//
import SwiftUI

struct FeedView: View {
    @ObservedObject var keyVersesVM = KeyVersesViewModel()
    @ObservedObject var ayahInsightsVM = AyahInsightsViewModel()
    @ObservedObject var keyThemesVM = KeyThemesViewModel()
    @ObservedObject var surahOverviewVM = SurahOverviewViewModel()
    @ObservedObject var supplicationsVM = QuranicSupplicationsViewModel()
    @ObservedObject var arabicWordsVM = ArabicWordsViewModel()

    @EnvironmentObject var favourites: FavouritesStore
    @AppStorage("selectedArabicFont") private var selectedFont: String = "Lateef" //default x

    @State private var shuffledFeed: [FeedItem] = []
    @State private var expandedItem: FeedItem?
    @State private var itemForReflection: FeedItem?
    @State private var itemForFolder: FavouriteItemWrapper?

    var body: some View {
        GeometryReader { geo in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(shuffledFeed.indices, id: \.self) { index in
                        let item = shuffledFeed[index]
                        VStack(spacing: 24) {
                            VStack(spacing: 4) {
                                Text(item.categoryLabel)
                                    .font(.headline)
                                    .foregroundColor(Color(hex: "A46A79"))
                                    .fontWeight(.medium)

                                if !item.surahName.isEmpty {
                                    Text(item.surahName)
                                        .font(.subheadline)
                                        .foregroundColor(Color(hex: "A46A79"))
                                }
                            }

                            feedContent(for: item)

                            feedButtons(for: item)
                                .padding(.top, 12)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 56)
                        .padding(.bottom, 40)
                        .frame(height: geo.size.height - 56)
                        .background(Color(.systemBackground))
                        .containerRelativeFrame(.vertical)
                    }
                }
            }
            .scrollTargetBehavior(.paging)
            .ignoresSafeArea()
            .overlay(alignment: .top) {
                ZStack {
                    Color(hex: "722345").ignoresSafeArea()
                    HStack {
                        Button(action: generateShuffledFeed) {
                            Image(systemName: "arrow.clockwise")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                        .padding(.leading, 16)

                        Spacer()

                        Text("Feed")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hex: "D4B4AC"))

                        Spacer()
                        Spacer().frame(width: 32)
                    }
                    .padding(.vertical, 8)
                }
                .frame(height: 56)
            }
            .onAppear(perform: generateShuffledFeed)
            .sheet(item: $expandedItem) {
                if let verse = $0.keyVerse {
                    FullVerseView(verse: verse)
                } else if let supp = $0.quranicSupplication {
                    FullSupplicationView(supp: supp)
                } else {
                    FullTextView(title: $0.categoryLabel, text: $0.plainText)
                }
            }
            .sheet(item: $itemForReflection) {
                ReflectionEditorView(
                    prefilledTitle: "",
                    prefilledBody: "",
                    prefilledSourceText: $0.plainText
                )
            }
            .sheet(item: $itemForFolder) {
                FavouritesCreatedView(item: $0.item)
                    .environmentObject(favourites)
            }
        }
        .navigationBarHidden(true)
    }

    func generateShuffledFeed() {
        var allItems: [FeedItem] = []
        allItems += keyVersesVM.allSurahs.flatMap { post in
            post.posts.map { FeedItem(keyVerse: $0, surahName: post.surah, categoryLabel: "Key Verses") }
        }
        allItems += ayahInsightsVM.allSurahs.flatMap { post in
            post.posts.map { FeedItem(ayahInsight: $0, surahName: post.surah, categoryLabel: "Ayah Insights") }
        }
        allItems += keyThemesVM.allSurahs.flatMap { post in
            post.posts.map { FeedItem(keyTheme: $0, surahName: post.surah, categoryLabel: "Key Themes & Messages") }
        }
        allItems += surahOverviewVM.allSurahs.flatMap { post in
            post.posts.map { FeedItem(surahOverview: $0, surahName: post.surah, categoryLabel: "Surah Overview") }
        }
        allItems += supplicationsVM.supplications.map {
            FeedItem(quranicSupplication: $0, categoryLabel: "Quranic Supplications")
        }
        allItems += arabicWordsVM.words.map {
            FeedItem(arabicWord: $0, categoryLabel: "Arabic Words")
        }
        shuffledFeed = allItems.shuffled()
    }

    private func feedButtons(for item: FeedItem) -> some View {
        HStack(spacing: 20) {
            Button {
                itemForReflection = item
            } label: {
                iconCircle("square.and.pencil")
            }

            Button {
                if let actualItem = item.unwrap() {
                    if favourites.isFavourited(actualItem) {
                        favourites.removeFromFavourites(actualItem)
                    } else {
                        itemForFolder = FavouriteItemWrapper(id: actualItem.id, item: actualItem)
                    }
                }
            } label: {
                let isFaved = item.unwrap().map { favourites.isFavourited($0) } ?? false
                Image(systemName: isFaved ? "heart.fill" : "heart")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(isFaved ? Color(hex: "C33B76") : Color(.gray))
                    .padding(16)
                    .background(Color(.white))
                    .clipShape(Circle())
                    .shadow(radius: 3)
            }

            Button {
                share(item.plainText)
            } label: {
                iconCircle("square.and.arrow.up", size: CGSize(width: 22, height: 24))
            }
        }
    }

    private func iconCircle(_ systemName: String, size: CGSize = CGSize(width: 25, height: 25)) -> some View {
        Image(systemName: systemName)
            .resizable()
            .frame(width: size.width, height: size.height)
            .foregroundColor(Color(hex: "722345"))
            .padding(16)
            .background(Color(.white))
            .clipShape(Circle())
            .shadow(radius: 3)
    }

    private func share(_ text: String) {
        guard let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let window = scene.windows.first else { return }

        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        window.rootViewController?.present(activityVC, animated: true)
    }

    @ViewBuilder
    func feedContent(for item: FeedItem) -> some View {
        if let verse = item.keyVerse {
            VStack(spacing: 20) {
                Text(verse.title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(.label))

                Text(verse.arabic)
                    .font(.custom(selectedFont, size: UIFont.preferredFont(forTextStyle: .title1).pointSize)) // dynamic
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(.label))

                Text(verse.transliteration)
                    .italic()
                    .foregroundColor(Color(.secondaryLabel))

                expandableText(verse.translation, limit: 200) {
                    expandedItem = item
                }
            }
        } else if let insight = item.ayahInsight {
            VStack(spacing: 20) {
                Text(insight.title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(.label))

                expandableText(insight.translation) {
                    expandedItem = item
                }
            }
        } else if let theme = item.keyTheme {
            expandableText(theme.translation, limit: 800) {
                expandedItem = item
            }
        } else if let overview = item.surahOverview {
            Text(overview.translation)
                .font(.body)
                .multilineTextAlignment(.leading)
                .foregroundColor(Color(.label))
        } else if let supp = item.quranicSupplication {
            VStack(spacing: 20) {
                Text(supp.reference)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(.label))

                Text(supp.arabic)
                    .font(.custom(selectedFont, size: UIFont.preferredFont(forTextStyle: .title1).pointSize)) // dynamic
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(.label))

                Text(supp.transliteration)
                    .italic()
                    .foregroundColor(Color(.secondaryLabel))

                expandableText(supp.translation, limit: 200) {
                    expandedItem = item
                }

                if !supp.notes.isEmpty {
                    Text(supp.notes)
                        .font(.footnote)
                        .foregroundColor(Color(.secondaryLabel))
                }
            }
        } else if let word = item.arabicWord {
            VStack(spacing: 20) {
                Text(word.arabic)
                    .font(.custom(selectedFont, size: 42)) //  dynamic
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(.label))

                Text(word.transliteration)
                    .italic()
                    .foregroundColor(Color(.secondaryLabel))

                Text(word.translation)
                    .font(.body)
                    .multilineTextAlignment(.leading)
                    .foregroundColor(Color(.label))

                if !word.occurrences.isEmpty {
                    Text("Occurrences: \(word.occurrences)")
                        .font(.footnote)
                        .foregroundColor(Color(.secondaryLabel))
                }
            }
        } else if let text = item.text {
            expandableText(text) {
                expandedItem = item
            }
        } else {
            Text("No content available.")
                .foregroundColor(Color(.secondaryLabel))
                .font(.footnote)
        }
    }

    @ViewBuilder
    func expandableText(_ text: String, limit: Int = 350, action: @escaping () -> Void) -> some View {
        let isLong = text.count > limit
        if isLong {
            VStack(spacing: 12) {
                Text(text)
                    .font(.body)
                    .lineLimit(6)
                    .multilineTextAlignment(.leading)
                    .foregroundColor(Color(.label))

                Button("Expand", action: action)
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "722345"))
            }
        } else {
            Text(text)
                .font(.body)
                .multilineTextAlignment(.leading)
                .foregroundColor(Color(.label))
        }
    }
}



// MARK: - Helper: unwrap real FavouritableItem
extension FeedItem {
    func unwrap() -> (any FavouritableItem)? {
        return keyVerse ?? ayahInsight ?? keyTheme ?? surahOverview ?? quranicSupplication ?? arabicWord
    }
}


// MARK: - FeedItem Struct
struct FeedItem: Identifiable, Equatable {
    var id = UUID()
    var keyVerse: KeyVerse?
    var ayahInsight: AyahInsight?
    var keyTheme: KeyTheme?
    var surahOverview: SurahOverview?
    var quranicSupplication: QuranicSupplication?
    var arabicWord: ArabicWord?
    var text: String?
    var surahName: String = ""
    var categoryLabel: String = ""

    var plainText: String {
        if let text = text { return text }
        if let ayahInsight = ayahInsight { return ayahInsight.translation }
        if let keyTheme = keyTheme { return keyTheme.translation }
        if let surahOverview = surahOverview { return surahOverview.translation }
        if let quranicSupplication = quranicSupplication {
            return [
                quranicSupplication.reference,
                quranicSupplication.arabic,
                quranicSupplication.transliteration,
                quranicSupplication.translation,
                quranicSupplication.notes
            ].joined(separator: "\n\n")
        }
        if let arabicWord = arabicWord {
            return [
                arabicWord.arabic,
                arabicWord.transliteration,
                arabicWord.translation,
                arabicWord.occurrences
            ].joined(separator: "\n\n")
        }
        if let keyVerse = keyVerse {
            return [
                keyVerse.title,
                keyVerse.arabic,
                keyVerse.transliteration,
                keyVerse.translation
            ].joined(separator: "\n\n")
        }
        return ""
    }

    static func == (lhs: FeedItem, rhs: FeedItem) -> Bool {
        lhs.id == rhs.id
    }
}



