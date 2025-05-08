//
//  FavouritesDetailView.swift
//  Ilm-quranLearning
//
//  Created by Ayesha Suleman on 19/04/2025.
//
import SwiftUI

struct ExpandedTextVerse: Identifiable, Equatable {
    let id = UUID()
    let verse: KeyVerse
}

struct ExpandedTextTheme: Identifiable, Equatable {
    let id = UUID()
    let theme: KeyTheme
}

struct ExpandedTextInsight: Identifiable, Equatable {
    let id = UUID()
    let insight: AyahInsight
}

struct FavouriteItemWrapper: Identifiable {
    let id: String
    let item: any FavouritableItem
}

struct FavouritesDetailView: View {
    let favouritesList: [any FavouritableItem]
    let selectedItem: any FavouritableItem

    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favourites: FavouritesStore
    @AppStorage("selectedArabicFont") private var selectedFont: String = "Lateef" // defualtt

    @State private var expandedVerse: ExpandedTextVerse?
    @State private var expandedTheme: ExpandedTextTheme?
    @State private var expandedInsight: ExpandedTextInsight?
    @State private var expandedSupp: QuranicSupplication?
    @State private var themeForReflectionVerse: KeyVerse?
    @State private var themeForReflectionTheme: KeyTheme?
    @State private var themeForReflectionOverview: SurahOverview?
    @State private var insightForReflection: AyahInsight?
    @State private var wordForReflection: ArabicWord?
    @State private var suppForReflection: QuranicSupplication?
    @State private var selectedItemForFolder: FavouriteItemWrapper?

    var body: some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(favouritesList.indices, id: \.self) { index in
                            let item = favouritesList[index]
                            VStack(spacing: 24) {
                                headerText(for: item)
                                contentBlock(for: item)
                                actionButtons(for: item)
                                    .padding(.bottom, 32)
                            }
                            .frame(height: geo.size.height - 56)
                            .frame(maxWidth: .infinity)
                            .background(Color(.systemBackground))
                            .containerRelativeFrame(.vertical)
                            .id(index)
                        }
                    }
                    .scrollTargetLayout()
                    .onAppear {
                        if let idx = favouritesList.firstIndex(where: { $0.id == selectedItem.id }) {
                            proxy.scrollTo(idx, anchor: .top)
                        }
                    }
                }
                .scrollTargetBehavior(.paging)
                .ignoresSafeArea()
                .overlay(alignment: .top) { topBar() }

                .sheet(item: $expandedVerse) { FullVerseView(verse: $0.verse) }
                .sheet(item: $expandedTheme) { FullThemeView(theme: $0.theme) }
                .sheet(item: $expandedInsight) { FullInsightsView(insight: $0.insight) }
                .sheet(item: $expandedSupp) { FullSupplicationView(supp: $0) }

                .sheet(item: $themeForReflectionTheme) {
                    ReflectionEditorView(prefilledTitle: "", prefilledBody: "", prefilledSourceText: $0.translation)
                }

                .sheet(item: $themeForReflectionVerse) {
                    ReflectionEditorView(
                        prefilledTitle: "",
                        prefilledBody: "",
                        prefilledSourceText: [
                            $0.title,
                            $0.arabic,
                            $0.transliteration,
                            $0.translation
                        ].joined(separator: "\n\n")
                    )
                }

                .sheet(item: $themeForReflectionOverview) {
                    ReflectionEditorView(prefilledTitle: "", prefilledBody: "", prefilledSourceText: $0.translation)
                }

                .sheet(item: $insightForReflection) {
                    ReflectionEditorView(prefilledTitle: $0.title, prefilledBody: "", prefilledSourceText: $0.translation)
                }

                .sheet(item: $wordForReflection) {
                    ReflectionEditorView(
                        prefilledTitle: "",
                        prefilledBody: "",
                        prefilledSourceText: [
                            $0.arabic,
                            $0.transliteration,
                            $0.translation,
                            $0.occurrences
                        ].joined(separator: "\n\n")
                    )
                }

                .sheet(item: $suppForReflection) {
                    ReflectionEditorView(
                        prefilledTitle: $0.reference,
                        prefilledBody: "",
                        prefilledSourceText: [
                            $0.arabic,
                            $0.transliteration,
                            $0.translation,
                            $0.notes
                        ].joined(separator: "\n\n")
                    )
                }

                .sheet(item: $selectedItemForFolder) {
                    FavouritesCreatedView(item: $0.item)
                        .environmentObject(favourites)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }

    private func topBar() -> some View {
        ZStack {
            Color(hex: "722345").ignoresSafeArea(edges: .top)
            HStack {
                Button { presentationMode.wrappedValue.dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                .padding(.leading, 16)

                Spacer()

                Text("Favourites")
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

    private func headerText(for item: any FavouritableItem) -> some View {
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
        .padding(.top, 72)
    }

    @ViewBuilder
    private func contentBlock(for item: any FavouritableItem) -> some View {
        VStack(spacing: 20) {
            switch item {
            case let verse as KeyVerse:
                Text(verse.title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                Text(verse.arabic)
                    .font(.custom(selectedFont, size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                    .multilineTextAlignment(.center)
                Text(verse.transliteration)
                    .italic()
                    .foregroundColor(.gray)

                HStack {
                    Spacer()
                    ExpandableTextView(
                        title: verse.title,
                        text: verse.translation,
                        extra: [verse.arabic, verse.transliteration]
                    ) {
                        expandedVerse = ExpandedTextVerse(verse: verse)
                    }
                    Spacer()
                }

            case let theme as KeyTheme:
                HStack {
                    Spacer()
                    ExpandableTextView(
                        title: theme.categoryLabel,
                        text: theme.translation,
                        extra: []
                    ) {
                        expandedTheme = ExpandedTextTheme(theme: theme)
                    }
                    Spacer()
                }

            case let insight as AyahInsight:
                Text(insight.title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)

                HStack {
                    Spacer()
                    ExpandableTextView(
                        title: insight.title,
                        text: insight.translation,
                        extra: []
                    ) {
                        expandedInsight = ExpandedTextInsight(insight: insight)
                    }
                    Spacer()
                }

            case let word as ArabicWord:
                Text(word.arabic)
                    .font(.custom(selectedFont, size: 42))
                    .fontWeight(.semibold)
                Text(word.transliteration)
                    .italic()
                    .foregroundColor(.gray)
                Text(word.translation)
                    .font(.body)
                    .multilineTextAlignment(.center)
                Text(word.occurrences)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

            case let supp as QuranicSupplication:
                Text(supp.reference)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                Text(supp.arabic)
                    .font(.custom(selectedFont, size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                    .multilineTextAlignment(.center)
                Text(supp.transliteration)
                    .italic()
                    .foregroundColor(.gray)

                HStack {
                    Spacer()
                    ExpandableTextView(
                        title: supp.reference,
                        text: [supp.translation, supp.notes]
                            .filter { !$0.isEmpty }
                            .joined(separator: "\n\n"),
                        extra: [supp.arabic, supp.transliteration]
                    ) {
                        expandedSupp = supp
                    }
                    Spacer()
                }

            default:
                HStack {
                    Spacer()
                    ExpandableTextView(
                        title: item.categoryLabel,
                        text: item.translation,
                        extra: []
                    ) {}
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func actionButtons(for item: any FavouritableItem) -> some View {
        HStack(spacing: 20) {
            if let theme = item as? KeyTheme {
                Button { themeForReflectionTheme = theme } label: { iconCircle("square.and.pencil") }
            } else if let verse = item as? KeyVerse {
                Button { themeForReflectionVerse = verse } label: { iconCircle("square.and.pencil") }
            } else if let overview = item as? SurahOverview {
                Button { themeForReflectionOverview = overview } label: { iconCircle("square.and.pencil") }
            } else if let insight = item as? AyahInsight {
                Button { insightForReflection = insight } label: { iconCircle("square.and.pencil") }
            } else if let word = item as? ArabicWord {
                Button { wordForReflection = word } label: { iconCircle("square.and.pencil") }
            } else if let supp = item as? QuranicSupplication {
                Button { suppForReflection = supp } label: { iconCircle("square.and.pencil") }
            }

            Button {
                if favourites.isFavourited(item) {
                    favourites.removeFromFavourites(item)
                } else {
                    selectedItemForFolder = FavouriteItemWrapper(id: item.id, item: item)
                }
            } label: {
                Image(systemName: favourites.isFavourited(item) ? "heart.fill" : "heart")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(favourites.isFavourited(item) ? Color(hex: "C33B76") : .gray)
                    .padding(16)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(radius: 3)
            }

            Button {
                share(item.translation)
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
            .background(Color.white)
            .clipShape(Circle())
            .shadow(radius: 3)
    }

    private func share(_ text: String) {
        guard let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let window = scene.windows.first else { return }

        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        window.rootViewController?.present(activityVC, animated: true)
    }
}




struct ExpandableTextView: View {
    let title: String
    let text: String
    let extra: [String]
    let onExpand: () -> Void

    @State private var showExpand = false
    private let displayLimit = 10
    private let charThreshold = 300

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Visible  content
            Text(text)
                .font(.body)
                .multilineTextAlignment(.leading)
                .lineLimit(displayLimit)
                .truncationMode(.tail)
                .background(
                    GeometryReader { proxy in
                        Color.clear.onAppear {
                            let combined = ([text] + extra).joined(separator: "\n")
                            let totalChars = combined.count
                            let heightLimit = UIFont.preferredFont(forTextStyle: .body).lineHeight * CGFloat(displayLimit)
                            showExpand = totalChars > charThreshold || proxy.size.height > heightLimit
                        }
                    }
                    .hidden()
                )

            //  Expand button 
            if showExpand {
                HStack {
                    Spacer()
                    Button("Expand") {
                        onExpand()
                    }
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "722345"))
                    Spacer()
                }
            }
        }
    }
}
