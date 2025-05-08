//
//  PostDetailView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 10/04/2025.
//
import SwiftUI

struct IdentifiableItem: Identifiable {
    let id: String
    let item: any FavouritableItem
}

struct KeyVersesDetailView: View {
    let verses: [KeyVerse]
    let selectedVerse: KeyVerse

    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favourites: FavouritesStore
    @AppStorage("selectedArabicFont") var selectedFont: String = "Lateef"

    @State private var expandedVerse: KeyVerse?
    @State private var themeForReflectionVerse: KeyVerse?
    @State private var selectedItemForFolder: IdentifiableItem?

    var body: some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(verses.indices, id: \.self) { index in
                            let verse = verses[index]
                            VStack(spacing: 24) {
                                headerText(for: verse)
                                contentBlock(for: verse)
                                actionButtons(for: verse)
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
                        if let idx = verses.firstIndex(of: selectedVerse) {
                            proxy.scrollTo(idx, anchor: .top)
                        }
                    }
                }
                .scrollTargetBehavior(.paging)
                .ignoresSafeArea()
                .overlay(alignment: .top) {
                    topBar
                }
                .sheet(item: $expandedVerse) { verse in
                    FullVerseView(verse: verse)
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
                .sheet(item: $selectedItemForFolder) {
                    FavouritesCreatedView(item: $0.item)
                        .environmentObject(favourites)
                }
            }
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }

    private var topBar: some View {
        ZStack {
            Color(hex: "722345").ignoresSafeArea(edges: .top)
            HStack {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                .padding(.leading, 16)

                Spacer()

                Text("Key Verses")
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

    private func headerText(for verse: KeyVerse) -> some View {
        VStack(spacing: 4) {
            Text(verse.categoryLabel)
                .font(.headline)
                .foregroundColor(Color(hex: "A46A79"))
                .fontWeight(.medium)

            if !verse.surahName.isEmpty {
                Text(verse.surahName)
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "A46A79"))
            }
        }
        .padding(.top, 72)
    }

    private func contentBlock(for verse: KeyVerse) -> some View {
        VStack(spacing: 20) {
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

            expandableText(for: verse)
        }
        .padding(.horizontal, 20)
    }

    @ViewBuilder
    private func expandableText(for verse: KeyVerse) -> some View {
        let displayLimit = 5
        @State var showExpand = false
        let text = verse.translation

        VStack(spacing: 12) {
            Text(text)
                .font(.body)
                .multilineTextAlignment(.leading)
                .lineLimit(displayLimit)
                .background(
                    Text(text)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                        .background(GeometryReader { proxy in
                            Color.clear.onAppear {
                                let fullHeight = proxy.size.height
                                showExpand = fullHeight > CGFloat(displayLimit) * UIFont.preferredFont(forTextStyle: .body).lineHeight
                            }
                        })
                        .hidden()
                )

            if showExpand || text.count > 150 {
                Button("Expand") {
                    expandedVerse = verse
                }
                .font(.subheadline)
                .foregroundColor(Color(hex: "722345"))
            }
        }
    }

    @ViewBuilder
    private func actionButtons(for item: any FavouritableItem) -> some View {
        HStack(spacing: 20) {
            if let verse = item as? KeyVerse {
                Button {
                    themeForReflectionVerse = verse
                } label: {
                    iconCircle("square.and.pencil")
                }
            }

            Button {
                if favourites.isFavourited(item) {
                    favourites.removeFromFavourites(item)
                } else {
                    selectedItemForFolder = IdentifiableItem(id: item.id, item: item)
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
        guard let scene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let window = scene.windows.first else { return }

        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        window.rootViewController?.present(activityVC, animated: true)
    }
}

//  FullVerseView

struct FullVerseView: View {
    let verse: KeyVerse
    @Environment(\.dismiss) var dismiss
    @AppStorage("selectedArabicFont") var selectedFont: String = "Lateef" // default arabic font

    var body: some View {
        VStack(spacing: 20) {
            ZStack(alignment: .bottom) {
                Color(hex: "722345").ignoresSafeArea(edges: .top)

                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    .padding(.leading, 16)

                    Spacer()

                    Text("Full Verse")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(hex: "D4B4AC"))

                    Spacer()
                    Spacer().frame(width: 32)
                }
                .padding(.vertical, 8)
            }
            .frame(height: 56)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(verse.title)
                        .font(.title3)
                        .bold()

                    Text(verse.arabic)
                        .font(.custom(selectedFont, size: UIFont.preferredFont(forTextStyle: .title1).pointSize)) // uses selected font

                    Text(verse.transliteration)
                        .italic()
                        .foregroundColor(.gray)

                    Text(verse.translation)
                        .font(.body)
                }
                .padding()
            }
        }
    }
}



