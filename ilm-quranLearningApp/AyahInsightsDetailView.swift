//
//  AyahInsightsDetailView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 14/04/2025.
//
import SwiftUI

struct AyahInsightsDetailView: View {
    let insights: [AyahInsight]
    let selectedInsight: AyahInsight
    let surahTitle: String

    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favourites: FavouritesStore

    @State private var expandedInsight: AyahInsight?
    @State private var currentIndex: Int = 0
    @State private var selectedItemForFolder: FavouriteItemWrapper?
    @State private var insightForReflection: AyahInsight?

    var body: some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(insights.indices, id: \.self) { index in
                            insightCard(for: insights[index], index: index, geo: geo)
                        }
                    }
                    .scrollTargetLayout()
                    .onAppear {
                        if let selectedIndex = insights.firstIndex(of: selectedInsight) {
                            currentIndex = selectedIndex
                            proxy.scrollTo(currentIndex, anchor: .top)
                        }
                    }
                }
                .scrollTargetBehavior(.paging)
                .ignoresSafeArea()
                .overlay(alignment: .top) { topBar }
                .sheet(item: $expandedInsight) {
                    FullInsightsView(insight: $0)
                }
                .sheet(item: $insightForReflection) {
                    ReflectionEditorView(
                        prefilledTitle: $0.title,
                        prefilledBody: "",
                        prefilledSourceText: $0.translation
                    )
                }
                .sheet(item: $selectedItemForFolder) { wrapper in
                    FavouritesCreatedView(item: wrapper.item)
                        .environmentObject(favourites)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }

    private func insightCard(for insight: AyahInsight, index: Int, geo: GeometryProxy) -> some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            GeometryReader { innerGeo in
                VStack {
                    Spacer()

                    VStack(spacing: 4) {
                        Text("Ayat Insight")
                            .font(.headline)
                            .foregroundColor(Color(hex: "A46A79"))
                            .fontWeight(.medium)

                        Text(surahTitle)
                            .font(.subheadline)
                            .foregroundColor(Color(hex: "A46A79"))
                    }
                    .padding(.top, 72)

                    VStack(spacing: 20) {
                        Text(insight.title)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)

                        let isLong = insight.translation.count > 350

                        if isLong {
                            Text(insight.translation)
                                .font(.body)
                                .lineLimit(6)
                                .multilineTextAlignment(.leading)

                            Button("Expand") {
                                expandedInsight = insight
                            }
                            .font(.subheadline)
                            .foregroundColor(Color(hex: "722345"))
                        } else {
                            Text(insight.translation)
                                .font(.body)
                                .multilineTextAlignment(.leading)
                        }
                    }
                    .padding(.top, 24)
                    .padding(.horizontal, 20)

                    Spacer()

                    actionButtons(for: insight)
                        .padding(.bottom, 32)
                }
                .frame(width: innerGeo.size.width, height: innerGeo.size.height)
            }
        }
        .frame(height: geo.size.height - 56)
        .containerRelativeFrame(.vertical)
        .id(index)
    }

    private func actionButtons(for insight: AyahInsight) -> some View {
        HStack(spacing: 20) {
            Button {
                insightForReflection = insight
            } label: {
                iconCircle("square.and.pencil")
            }

            Button {
                if favourites.isFavourited(insight) {
                    favourites.removeFromFavourites(insight)
                } else {
                    selectedItemForFolder = FavouriteItemWrapper(id: insight.id, item: insight)
                }
            } label: {
                Image(systemName: favourites.isFavourited(insight) ? "heart.fill" : "heart")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(favourites.isFavourited(insight) ? Color(hex: "C33B76") : .gray)
                    .padding(16)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(radius: 3)
            }

            Button {
                share(insight.translation)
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

                Text("Ayat Insights")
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


// ful text

struct FullInsightsView: View {
    let insight: AyahInsight
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        VStack(spacing: 0) {
            // top Bar
            ZStack(alignment: .bottom) {
                Color(hex: "722345").ignoresSafeArea(edges: .top)

                HStack {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    .padding(.leading, 16)

                    Spacer()

                    Text("Full Ayah Insight")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(hex: "D4B4AC"))

                    Spacer()
                    Spacer().frame(width: 32)
                }
                .padding(.vertical, 8)
            }
            .frame(height: 56)

            // Contentttt
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text(insight.title)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)

                    Text(insight.translation)
                        .font(.body)
                        .multilineTextAlignment(.leading)
                }
                .padding(20)
            }
        }
    }
}

