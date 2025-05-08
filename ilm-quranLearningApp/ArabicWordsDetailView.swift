//
//  ArabicWordsDetailView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 15/04/2025.
//
import SwiftUI

struct ArabicWordsDetailView: View {
    let words: [ArabicWord]
    let selected: ArabicWord

    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favourites: FavouritesStore
    @AppStorage("selectedArabicFont") var selectedFont: String = "Lateef"
    @State private var currentIndex: Int = 0
    @State private var selectedItemForFolder: FavouriteItemWrapper?
    @State private var wordForReflection: ArabicWord?

    var body: some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(words.indices, id: \.self) { index in
                            let word = words[index]
                            wordCard(for: word, index: index, geo: geo)
                        }
                    }
                    .scrollTargetLayout()
                    .onAppear {
                        if let selectedIndex = words.firstIndex(of: selected) {
                            currentIndex = selectedIndex
                            proxy.scrollTo(currentIndex, anchor: .top)
                        }
                    }
                }
                .scrollTargetBehavior(.paging)
                .ignoresSafeArea()
                .overlay(alignment: .top) { topBar }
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
                .sheet(item: $selectedItemForFolder) {
                    FavouritesCreatedView(item: $0.item)
                        .environmentObject(favourites)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }

    private func wordCard(for word: ArabicWord, index: Int, geo: GeometryProxy) -> some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea() // THIS CHANGED FOR DAKR MODE
            GeometryReader { innerGeo in
                VStack {
                    Spacer()

                    VStack(spacing: 20) {
                        Text(word.arabic)
                            .font(.custom(selectedFont, size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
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
                    }
                    .padding(.horizontal, 20)

                    Spacer()

                    actionButtons(for: word)
                        .padding(.bottom, 32)
                }
                .frame(width: innerGeo.size.width, height: innerGeo.size.height)
            }
        }
        .frame(height: geo.size.height - 56)
        .containerRelativeFrame(.vertical)
        .id(index)
    }


    private func actionButtons(for word: ArabicWord) -> some View {
        HStack(spacing: 20) {
            Button {
                wordForReflection = word
            } label: {
                iconCircle("square.and.pencil")
            }

            Button {
                if favourites.isFavourited(word) {
                    favourites.removeFromFavourites(word)
                } else {
                    selectedItemForFolder = FavouriteItemWrapper(id: word.id, item: word)
                }
            } label: {
                Image(systemName: favourites.isFavourited(word) ? "heart.fill" : "heart")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(favourites.isFavourited(word) ? Color(hex: "C33B76") : .gray)
                    .padding(16)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(radius: 3)
            }

            Button {
                share([
                    word.arabic,
                    word.transliteration,
                    word.translation,
                    word.occurrences
                ].joined(separator: "\n\n"))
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

    private var topBar: some View {
        ZStack {
            Color(hex: "722345").ignoresSafeArea()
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

                Text("Arabic Words")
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

    private func share(_ text: String) {
        guard let scene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let window = scene.windows.first else { return }

        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        window.rootViewController?.present(activityVC, animated: true)
    }
}

