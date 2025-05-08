//
//  UpdateDetails.swift
//  ilm-quranLearningApp
//
//  Created by Ayesha Suleman on 29/04/2025.
import SwiftUI

struct UpdateDetailsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var newUsername: String = ""
    @State private var newEmail: String = ""
    @State private var isSaving = false
    @State private var showSuccess = false

    var body: some View {
        VStack(spacing: 0) {
            //  Top Bar
            ZStack {
                Color(hex: "722345").ignoresSafeArea(edges: .top)

                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    .padding(.leading, 16)

                    Spacer()

                    Text("Update Details")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(hex: "D4B4AC"))

                    Spacer()
                    Spacer().frame(width: 32)
                }
                .padding(.vertical, 8)
            }
            .frame(height: 56)

            //  Form
            ScrollView {
                VStack(spacing: 20) {
                    inputSection(label: "Change Username", text: $newUsername, error: viewModel.usernameError)
                    inputSection(label: "Change Email", text: $newEmail, error: viewModel.emailError, keyboard: .emailAddress)

                    Button(action: saveChanges) {
                        if isSaving {
                            ProgressView().frame(maxWidth: .infinity).padding()
                        } else {
                            Text("Save Changes")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex: "A46A79"))
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                    }
                    .disabled(isSaving)
                    .padding(.top, 10)

                    Spacer()
                }
                .padding()
            }
            .background(Color(.systemBackground).ignoresSafeArea())
            .alert("Details updated!", isPresented: $showSuccess) {
                Button("OK") { dismiss() }
            }
            .task {
                newUsername = viewModel.username
                newEmail = viewModel.email
            }
        }
        .navigationBarHidden(true)
    }

    // Input Field Section
    func inputSection(
        label: String,
        text: Binding<String>,
        error: String? = nil,
        keyboard: UIKeyboardType = .default
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.headline)
                .foregroundColor(Color(.label))

            TextField("Enter \(label.lowercased())", text: text)
                .keyboardType(keyboard)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .padding()
                .background(Color(hex: "e4ccc2"))
                .cornerRadius(12)
                .foregroundColor(.black)
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)

            if let error = error {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
        }
    }

    //  Save Logic
    private func saveChanges() {
        viewModel.usernameError = nil
        viewModel.emailError = nil

        isSaving = true
        Task {
            await viewModel.updateUserDetails(newUsername: newUsername, newEmail: newEmail)
            await MainActor.run {
                isSaving = false
                if viewModel.usernameError == nil && viewModel.emailError == nil {
                    showSuccess = true
                }
            }
        }
    }
}




