//
//  SurahOverviewGridView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 14/04/2025.
//

import SwiftUI

struct SurahOverviewGridView: View {
    let surah: String
    let overviews: [SurahOverview]

    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favouritesStore: FavouritesStore
    @State private var hasLoaded = false
    @State private var readOverviewIDs: Set<String> = []

    var body: some View {
        GeometryReader { geo in
            let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 0), count: 3)
            let itemWidth = geo.size.width / 3

            VStack(spacing: 0) {
                // 🔝 Top Bar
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

                        Text("Surah Overviews")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hex: "D4B4AC"))

                        Spacer()

                        Text("\(readOverviewIDs.count)/\(overviews.count) read")
                            .font(.footnote)
                            .foregroundColor(.white)
                            .padding(.trailing, 16)
                    }
                    .padding(.vertical, 8)
                }
                .frame(height: 56)

                // 📍 Surah Name Centered
                HStack {
                    Spacer()
                    Text(surah)
                        .font(.subheadline)
                    Spacer()
                }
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
                            ForEach(overviews) { item in
                                overviewGridItem(overview: item, itemWidth: itemWidth)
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
    private func overviewGridItem(overview: SurahOverview, itemWidth: CGFloat) -> some View {
        ZStack(alignment: .bottomTrailing) {
            NavigationLink(
                destination: SurahOverviewDetailView(
                    overviews: overviews,
                    selectedOverview: overview,
                    surahTitle: surah
                )
                .onAppear {
                    readOverviewIDs.insert(overview.id)
                }
                .environmentObject(favouritesStore)
            ) {
                Text(overview.translation)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(6)
                    .multilineTextAlignment(.center)
                    .padding(6)
                    .frame(width: itemWidth, height: itemWidth)
                    .background(Color.white)
                    .border(Color.black, width: 0.5)
            }

            if favouritesStore.isFavourited(overview) {
                Image(systemName: "heart.fill")
                    .foregroundColor(Color(hex: "C33B76"))
                    .padding(6)
            }
        }
    }
}


