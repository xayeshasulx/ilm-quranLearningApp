//
//  PostsGridView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 10/04/2025.
//
import SwiftUI

struct KeyVersesGridView: View {
    let surah: String
    let verses: [KeyVerse]

    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favouritesStore: FavouritesStore
    @Environment(\.colorScheme) var colorScheme

    @State private var hasLoaded = false

    var body: some View {
        GeometryReader { geo in
            let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 0), count: 3)
            let itemWidth = geo.size.width / 3

            VStack(spacing: 0) {
                // Top bar
                ZStack(alignment: .bottom) {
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

                // Surah name
                Text(surah)
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal, 16)
                    .padding(.top, 10)

                if !hasLoaded {
                    ProgressView().onAppear {
                        favouritesStore.loadFoldersFromFirestore()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            hasLoaded = true
                        }
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 0) {
                            ForEach(verses) { verse in
                                verseGridItem(verse: verse, itemWidth: itemWidth)
                            }
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .navigationBarBackButtonHidden(true)
        }
    }

    @ViewBuilder
    private func verseGridItem(verse: KeyVerse, itemWidth: CGFloat) -> some View {
        ZStack(alignment: .bottomTrailing) {
            NavigationLink(
                destination: KeyVersesDetailView(verses: verses, selectedVerse: verse)
                    .environmentObject(favouritesStore)
            ) {
                VStack(spacing: 4) {
                    Text(verse.title)
                        .font(.caption2)
                        .foregroundColor(Color(.label))
                        .lineLimit(1)

                    Text(verse.translation)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(5)
                }
                .multilineTextAlignment(.center)
                .padding(6)
                .frame(width: itemWidth, height: itemWidth)
                .background(colorScheme == .dark ? Color.black : Color.white)
                .border(colorScheme == .dark ? Color.white : Color.black, width: 0.5)
            }

            if favouritesStore.isFavourited(verse) {
                Image(systemName: "heart.fill")
                    .foregroundColor(Color(hex: "C33B76"))
                    .padding(6)
            }
        }
    }
}






