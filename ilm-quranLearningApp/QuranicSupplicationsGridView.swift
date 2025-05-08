//
//  QuranicSupplicationsGridView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 15/04/2025.
//
import SwiftUI

struct QuranicSupplicationsGridView: View {
    @StateObject private var viewModel = QuranicSupplicationsViewModel()
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favouritesStore: FavouritesStore
    @Environment(\.colorScheme) var colorScheme
    @State private var hasLoaded = false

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

                        Text("Quranic Supplications")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hex: "D4B4AC"))

                        Spacer()
                        Spacer().frame(width: 32)
                    }
                    .padding(.vertical, 8)
                }
                .frame(height: 56)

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
                            ForEach(viewModel.supplications) { supp in
                                suppGridItem(supp: supp, itemWidth: itemWidth)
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
    private func suppGridItem(supp: QuranicSupplication, itemWidth: CGFloat) -> some View {
        ZStack(alignment: .bottomTrailing) {
            NavigationLink(
                destination: QuranicSupplicationsDetailView(
                    supplications: viewModel.supplications,
                    selected: supp
                )
                .environmentObject(favouritesStore)
            ) {
                VStack(spacing: 0) {
                    Text(supp.reference)
                        .font(.caption2)
                        .foregroundColor(Color(.label))
                        .lineLimit(1)
                        .padding(4)

                    Text(supp.translation)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(4)
                        .multilineTextAlignment(.center)
                        .padding(6)
                }
                .frame(width: itemWidth, height: itemWidth)
                .background(colorScheme == .dark ? Color.black : Color.white)
                .border(colorScheme == .dark ? Color.white : Color.black, width: 0.5)
            }

            if favouritesStore.isFavourited(supp) {
                Image(systemName: "heart.fill")
                    .foregroundColor(Color(hex: "C33B76"))
                    .padding(6)
            }
        }
    }
}




