//
//  AppearanceSelectionView.swift
//  ilm-quranLearningApp
//
//  Created by Ayesha Suleman on 29/04/2025.
//
import SwiftUI

struct AppearanceSelectionView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appearanceManager: AppearanceManager

    let options: [(label: String, tag: String, icon: String)] = [
        ("System Default", "system", "circle.lefthalf.filled"), // mix
        ("Light Mode", "light", "sun.max.fill"),                // sun
        ("Dark Mode", "dark", "moon.fill")                      // moon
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

                    Text("App Appearance")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(hex: "D4B4AC"))

                    Spacer()
                    Spacer().frame(width: 32)
                }
                .padding(.vertical, 8)
            }
            .frame(height: 56)

            // appearance Options
            VStack(alignment: .leading, spacing: 16) {
                Text("Choose Appearance")
                    .font(.headline)
                    .padding(.top)
                    .padding(.horizontal)

                ForEach(options, id: \.tag) { option in
                    Button {
                        appearanceManager.selectedAppearanceRawValue = option.tag
                    } label: {
                        HStack {
                            Image(systemName: option.icon)
                                .foregroundColor(.white)
                                .frame(width: 24)

                            Text(option.label)
                                .foregroundColor(.white)

                            Spacer()

                            Image(systemName: appearanceManager.selectedAppearanceRawValue == option.tag ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(.white)
                        }
                        .padding()
                        .background(Color(hex: "A46A79"))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }

                Spacer()
            }
            .padding(.top, 16)
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .navigationBarHidden(true)
    }
}


