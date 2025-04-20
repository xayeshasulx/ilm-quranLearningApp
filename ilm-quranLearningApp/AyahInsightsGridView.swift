//
//  AyahInsightsGridView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 14/04/2025.
//
import SwiftUI

struct AyahInsightsGridView: View {
    let surah: String
    let insights: [AyahInsight]

    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favouritesStore: FavouritesStore
    @State private var hasLoaded = false
    @State private var readInsightIDs: Set<String> = []

    var body: some View {
        GeometryReader { geo in
            let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 0), count: 3)
            let itemWidth = geo.size.width / 3

            VStack(spacing: 0) {
                // 🔝 Top Bar with Progress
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

                        Text("Ayah Insights")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hex: "D4B4AC"))

                        Spacer()

                        Text("\(readInsightIDs.count)/\(insights.count) read")
                            .font(.footnote)
                            .foregroundColor(.white)
                            .padding(.trailing, 16)
                    }
                    .padding(.vertical, 8)
                }
                .frame(height: 56)

                // Surah Centered
                Text(surah)
                    .font(.subheadline)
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
                            ForEach(insights) { insight in
                                insightGridItem(insight: insight, itemWidth: itemWidth)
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
    private func insightGridItem(insight: AyahInsight, itemWidth: CGFloat) -> some View {
        let enrichedInsights = insights.map {
            AyahInsight(id: $0.id, title: $0.title, translation: $0.translation, surahName: surah)
        }
        let selected = AyahInsight(id: insight.id, title: insight.title, translation: insight.translation, surahName: surah)

        ZStack(alignment: .bottomTrailing) {
            NavigationLink(
                destination: AyahInsightsDetailView(
                    insights: enrichedInsights,
                    selectedInsight: selected,
                    surahTitle: surah
                )
                .onAppear {
                    readInsightIDs.insert(insight.id)
                }
                .environmentObject(favouritesStore)
            ) {
                VStack(spacing: 0) {
                    Text(insight.title)
                        .font(.caption2)
                        .foregroundColor(.black)
                        .lineLimit(1)
                        .padding(4)

                    Text(insight.translation)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(4)
                        .multilineTextAlignment(.center)
                        .padding(6)
                }
                .frame(width: itemWidth, height: itemWidth)
                .background(Color.white)
                .border(Color.black, width: 0.5)
            }

            if favouritesStore.isFavourited(insight) {
                Image(systemName: "heart.fill")
                    .foregroundColor(Color(hex: "C33B76"))
                    .padding(6)
            }
        }
    }
}


