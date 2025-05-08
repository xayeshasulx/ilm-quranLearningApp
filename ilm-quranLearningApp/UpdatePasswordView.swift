//
//  UpdatePasswordView.swift
//  ilm-quranLearningApp
//
//  Created by Ayesha Suleman on 29/04/2025.
//
import SwiftUI
import FirebaseAuth

struct UpdatePasswordView: View {
    @Environment(\.dismiss) var dismiss
    @State private var currentPassword: String = ""
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""

    @State private var isSaving = false
    @State private var showSuccess = false

    @State private var passwordError: String?
    @State private var confirmError: String?
    @State private var currentError: String?

    @State private var showCurrent = false
    @State private var showNew = false
    @State private var showConfirm = false

    var body: some View {
        VStack(spacing: 0) {
            //  Tpo Bar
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

                    Text("Update Password")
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
                VStack(spacing: 20) {
                    // Inputs with eye toggle and error display
                    passwordInput(label: "Current Password", text: $currentPassword, isVisible: $showCurrent, error: currentError)
                    passwordInput(label: "New Password", text: $newPassword, isVisible: $showNew, error: passwordError)
                    passwordInput(label: "Confirm New Password", text: $confirmPassword, isVisible: $showConfirm, error: confirmError)

                    // Save
                    Button(action: savePassword) {
                        if isSaving {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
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
            .alert("Password updated successfully!", isPresented: $showSuccess) {
                Button("OK") { dismiss() }
            }
        }
        .navigationBarHidden(true)
    }

    // Input Field with Eye and Error
    func passwordInput(label: String, text: Binding<String>, isVisible: Binding<Bool>, error: String?) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.headline)
                .foregroundColor(Color(.label))

            HStack {
                Group {
                    if isVisible.wrappedValue {
                        TextField("Enter \(label.lowercased())", text: text)
                    } else {
                        SecureField("Enter \(label.lowercased())", text: text)
                    }
                }
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .foregroundColor(.black)

                Button(action: {
                    isVisible.wrappedValue.toggle()
                }) {
                    Image(systemName: isVisible.wrappedValue ? "eye.slash" : "eye")
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(Color(hex: "e4ccc2"))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)

            if let error = error {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }

    // Save Logiccc
    private func savePassword() {
        currentError = nil
        passwordError = nil
        confirmError = nil

        guard !currentPassword.isEmpty,
              !newPassword.isEmpty,
              !confirmPassword.isEmpty else {
            if currentPassword.isEmpty { currentError = "Required" }
            if newPassword.isEmpty { passwordError = "Required" }
            if confirmPassword.isEmpty { confirmError = "Required" }
            return
        }

        guard newPassword.count >= 6 else {
            passwordError = "Password must be at least 6 characters."
            return
        }

        guard newPassword == confirmPassword else {
            confirmError = "Passwords do not match."
            return
        }

        isSaving = true
        reauthenticateAndChangePassword()
    }

    private func reauthenticateAndChangePassword() {
        guard let user = Auth.auth().currentUser,
              let email = user.email else {
            currentError = "User not found."
            isSaving = false
            return
        }

        let credential = EmailAuthProvider.credential(withEmail: email, password: currentPassword)

        user.reauthenticate(with: credential) { _, error in
            if let error = error as NSError? {
                if AuthErrorCode(rawValue: error.code) == .wrongPassword {
                    self.currentError = "Incorrect current password."
                } else {
                    self.currentError = "Failed to reauthenticate: \(error.localizedDescription)"
                }
                self.isSaving = false
                return
            }

            user.updatePassword(to: newPassword) { error in
                if let error = error {
                    self.passwordError = "Failed to update password: \(error.localizedDescription)"
                } else {
                    self.showSuccess = true
                }
                self.isSaving = false
            }
        }
    }
}

