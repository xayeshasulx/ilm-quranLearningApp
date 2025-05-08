//
//  SurahOverviewDetailView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 14/04/2025.
//
import SwiftUI

struct SurahOverviewDetailView: View {
    let overviews: [SurahOverview]
    let selectedOverview: SurahOverview
    let surahTitle: String // new input

    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favourites: FavouritesStore

    @State private var currentIndex: Int = 0
    @State private var selectedItemForFolder: FavouriteItemWrapper?
    @State private var overviewForReflection: SurahOverview?

    var body: some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(overviews.indices, id: \.self) { index in
                            overviewCard(for: overviews[index], index: index, geo: geo)
                        }
                    }
                    .scrollTargetLayout()
                    .onAppear {
                        if let selectedIndex = overviews.firstIndex(of: selectedOverview) {
                            currentIndex = selectedIndex
                            proxy.scrollTo(currentIndex, anchor: .top)
                        }
                    }
                }
                .scrollTargetBehavior(.paging)
                .ignoresSafeArea()
                .overlay(alignment: .top) { topBar }
                .sheet(item: $overviewForReflection) {
                    ReflectionEditorView(
                        prefilledTitle: "",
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

    private func overviewCard(for overview: SurahOverview, index: Int, geo: GeometryProxy) -> some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea() // CHANGES
            GeometryReader { innerGeo in
                VStack {
                    Spacer()

                    VStack(spacing: 4) {
                        Text("Surah Overview")
                            .font(.headline)
                            .foregroundColor(Color(hex: "A46A79"))
                            .fontWeight(.medium)

                        Text(surahTitle)
                            .font(.subheadline)
                            .foregroundColor(Color(hex: "A46A79"))
                    }
                    .padding(.top, 72)

                    VStack(spacing: 20) {
                        Text(overview.translation)
                            .font(.body)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(.top, 24)
                    .padding(.horizontal, 20)

                    Spacer()

                    actionButtons(for: overview)
                        .padding(.bottom, 32)
                }
                .frame(width: innerGeo.size.width, height: innerGeo.size.height)
            }
        }
        .frame(height: geo.size.height - 56)
        .containerRelativeFrame(.vertical)
        .id(index)
    }

    private func actionButtons(for overview: SurahOverview) -> some View {
        HStack(spacing: 20) {
            Button {
                overviewForReflection = overview
            } label: {
                iconCircle("square.and.pencil")
            }

            Button {
                if favourites.isFavourited(overview) {
                    favourites.removeFromFavourites(overview)
                } else {
                    selectedItemForFolder = FavouriteItemWrapper(id: overview.id, item: overview)
                }
            } label: {
                Image(systemName: favourites.isFavourited(overview) ? "heart.fill" : "heart")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(favourites.isFavourited(overview) ? Color(hex: "C33B76") : .gray)
                    .padding(16)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(radius: 3)
            }

            Button {
                shareOverview(overview)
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

                Text("Surah Overviews")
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

    private func shareOverview(_ overview: SurahOverview) {
        guard let scene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let window = scene.windows.first else { return }

        let activityVC = UIActivityViewController(
            activityItems: [overview.translation],
            applicationActivities: nil
        )
        window.rootViewController?.present(activityVC, animated: true)
    }
}

