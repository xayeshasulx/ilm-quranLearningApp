//
//  ReflectionsView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 23/03/2025.
//
import SwiftUI

struct ReflectionsView: View {
    var reflection: Reflection

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var reflectionsStore: ReflectionsStore
    @EnvironmentObject var weeklyChallengeStore: WeeklyChallengeStore

    @State private var title: String = ""
    @State private var bodyText: String = ""
    @State private var isSaving = false
    @State private var showError = false

    // check is this reflection linked to any Weekly Challenge?
    private var isWeeklyChallenge: Bool {
        reflection.id.contains("_week")
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(.systemBackground).ignoresSafeArea() // CHANGES

            VStack(spacing: 0) {
                // Top Bar
                ZStack {
                    Color(hex: "722345")
                        .ignoresSafeArea(edges: .top)

                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                        .padding(.leading, 16)

                        Spacer()

                        Text("Reflections")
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
                    VStack(alignment: .leading, spacing: 0) {
                        if let source = reflection.sourceText, !source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Post:")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)

                                Text(source)
                                    .padding()
                                    .background(Color(hex: "D4B4AC"))
                                    .cornerRadius(8)
                                    .padding(.bottom, 16)
                            }
                        }

                        // Title Section
                        if isWeeklyChallenge {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Weekly Challenge Question:")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)

                                Text(title)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 4)
                                    .padding(.top, 8)
                            }
                            .padding(.bottom, 8)
                        } else {
                            ZStack(alignment: .topLeading) {
                                if title.isEmpty {
                                    Text("Title")
                                        .foregroundColor(.gray)
                                        .font(.title2)
                                        .padding(.horizontal, 6)
                                        .padding(.top, 10)
                                }

                                TextEditor(text: $title)
                                    .font(.title2)
                                    .padding(.horizontal, 4)
                                    .padding(.top, 8)
                                    .opacity(title.isEmpty ? 0.85 : 1)
                            }
                            .frame(minHeight: 50)
                            .padding(.bottom, 0)
                        }

                        Divider()
                            .padding(.vertical, 8)

                        // Body
                        ZStack(alignment: .topLeading) {
                            if bodyText.isEmpty {
                                Text("Type here...")
                                    .foregroundColor(.gray)
                                    .font(.body)
                                    .padding(.horizontal, 6)
                                    .padding(.top, 10)
                            }

                            TextEditor(text: $bodyText)
                                .font(.body)
                                .padding(.horizontal, 4)
                                .padding(.top, 8)
                                .opacity(bodyText.isEmpty ? 0.85 : 1)
                        }
                        .frame(minHeight: 300)

                        // Save Button
                        HStack {
                            Button(action: saveReflection) {
                                if isSaving {
                                    ProgressView()
                                        .frame(width: 300)
                                        .padding()
                                        .background(Color(hex: "A46A79"))
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                } else {
                                    Text("Save Reflection")
                                        .frame(width: 300)
                                        .padding()
                                        .background(Color(hex: "A46A79"))
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }
                            }
                            .disabled(isSaving)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 30)
                    }
                    .padding()
                }
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            title = reflection.title
            bodyText = reflection.body
        }
        .alert("Failed to save reflection.", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        }
    }

    private func saveReflection() {
        isSaving = true

        let safeTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Untitled" : title
        let safeBody = bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Untitled" : bodyText

        let updated = Reflection(
            id: reflection.id,
            title: safeTitle,
            body: safeBody,
            timestamp: Date(),
            sourceText: reflection.sourceText
        )

        reflectionsStore.save(updated) { success in
            if success {
                if isWeeklyChallenge {
                    let weekNumber = extractWeekNumber(from: reflection.id)
                    let updatedChallenge = WeeklyChallenge(
                        id: reflection.id,
                        weekNumber: weekNumber ?? Calendar.current.component(.weekOfYear, from: Date()),
                        question: safeTitle,
                        answer: safeBody,
                        timestamp: Date(),
                        postText: reflection.sourceText ?? ""
                    )
                    weeklyChallengeStore.save(updatedChallenge) { _ in }
                }
                isSaving = false
                dismiss()
            } else {
                isSaving = false
                showError = true
            }
        }
    }

    // Helper to extract week number from reflection ID
    private func extractWeekNumber(from id: String) -> Int? {
        if let range = id.range(of: "_week"),
           let week = Int(id[range.upperBound...]) {
            return week
        }
        return nil
    }
}










