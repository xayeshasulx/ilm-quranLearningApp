//
//  QuranicSupplicationsDetailView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 15/04/2025.
//
import SwiftUI

struct QuranicSupplicationsDetailView: View {
    let supplications: [QuranicSupplication]
    let selected: QuranicSupplication

    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var favourites: FavouritesStore
    @AppStorage("selectedArabicFont") private var selectedFont: String = "Lateef" 

    @State private var currentIndex: Int = 0
    @State private var selectedItemForFolder: FavouriteItemWrapper?
    @State private var suppForReflection: QuranicSupplication?
    @State private var expandedSupp: QuranicSupplication?

    var body: some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(supplications.indices, id: \.self) { index in
                            suppCard(for: supplications[index], index: index, geo: geo)
                        }
                    }
                    .scrollTargetLayout()
                    .onAppear {
                        if let selectedIndex = supplications.firstIndex(of: selected) {
                            currentIndex = selectedIndex
                            proxy.scrollTo(currentIndex, anchor: .top)
                        }
                    }
                }
                .scrollTargetBehavior(.paging)
                .ignoresSafeArea()
                .overlay(alignment: .top) { topBar }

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

                .sheet(item: $expandedSupp) {
                    FullSupplicationView(supp: $0)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }

    private func suppCard(for supp: QuranicSupplication, index: Int, geo: GeometryProxy) -> some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 24) {
                VStack(spacing: 20) {
                    Text("Quranic Supplication")
                        .font(.headline)
                        .foregroundColor(Color(hex: "A46A79"))
                        .fontWeight(.medium)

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
                            text: [
                                supp.translation,
                                supp.notes
                            ]
                            .filter { !$0.isEmpty }
                            .joined(separator: "\n\n"),
                            extra: [supp.arabic, supp.transliteration]
                        ) {
                            expandedSupp = supp
                        }
                        Spacer()
                    }
                }
                .padding(.horizontal, 20)

                Spacer()

                actionButtons(for: supp)
                    .padding(.bottom, 32)
            }
            .padding(.top, 72)
            .frame(height: geo.size.height - 56)
        }
        .containerRelativeFrame(.vertical)
        .id(index)
    }

    private func actionButtons(for supp: QuranicSupplication) -> some View {
        HStack(spacing: 20) {
            Button {
                suppForReflection = supp
            } label: {
                iconCircle("square.and.pencil")
            }

            Button {
                if favourites.isFavourited(supp) {
                    favourites.removeFromFavourites(supp)
                } else {
                    selectedItemForFolder = FavouriteItemWrapper(id: supp.id, item: supp)
                }
            } label: {
                Image(systemName: favourites.isFavourited(supp) ? "heart.fill" : "heart")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(favourites.isFavourited(supp) ? Color(hex: "C33B76") : .gray)
                    .padding(16)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(radius: 3)
            }

            Button {
                share([
                    supp.reference,
                    supp.arabic,
                    supp.transliteration,
                    supp.translation,
                    supp.notes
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
    }

    private func share(_ text: String) {
        guard let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let window = scene.windows.first else { return }

        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        window.rootViewController?.present(activityVC, animated: true)
    }
}

struct FullSupplicationView: View {
    let supp: QuranicSupplication
    @Environment(\.dismiss) var dismiss
    @AppStorage("selectedArabicFont") private var selectedFont: String = "Lateef"

    var body: some View {
        VStack(spacing: 0) {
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

                    Text("Full Supplication")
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
                VStack(alignment: .leading, spacing: 24) {
                    Text(supp.reference)
                        .font(.title3)
                        .bold()
                    Text(supp.arabic)
                        .font(.custom(selectedFont, size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                    Text(supp.transliteration)
                        .italic()
                        .foregroundColor(.gray)
                    Text(supp.translation)

                    if !supp.notes.isEmpty {
                        Text(supp.notes)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
            }
        }
    }
}



