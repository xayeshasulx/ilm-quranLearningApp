//
//  ArabicFontSelectionView.swift
//  ilm-quranLearningApp
//
//  Created by Ayesha Suleman on 30/04/2025.
//
import SwiftUI

struct ArabicFontSelectionView: View {
    @AppStorage("selectedArabicFont") private var selectedFont: String = "Lateef"
    @Environment(\.dismiss) var dismiss

    let availableFonts = [
        ("Lateef", "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ"),
        ("Amiri", "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ"),
        ("ScheherazadeNew", "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ"),
        ("NotoSansArabic-Regular", "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ")
    ]

    var body: some View {
        VStack(spacing: 0) {
            // top Bar
            ZStack {
                Color(hex: "722345").ignoresSafeArea(edges: .top)
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    .padding(.leading, 16)

                    Spacer()

                    Text("Arabic Text Display")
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
                VStack(spacing: 16) {
                    ForEach(availableFonts, id: \.0) { font in
                        Button {
                            selectedFont = font.0
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(font.0)
                                        .font(.subheadline)
                                        .foregroundColor(.white)

                                    Text(font.1)
                                        .font(.custom(font.0, size: 28))
                                        .foregroundColor(.white)
                                        .multilineTextAlignment(.leading)
                                }

                                Spacer()

                                Image(systemName: selectedFont == font.0 ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(.white)
                                    .font(.title3)
                            }
                            .padding()
                            .background(Color(hex: "A46A79"))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }

                    Spacer()
                }
                .padding(.top, 20)
            }
            .background(Color(.systemBackground).ignoresSafeArea())
        }
        .navigationBarHidden(true)
    }
}
