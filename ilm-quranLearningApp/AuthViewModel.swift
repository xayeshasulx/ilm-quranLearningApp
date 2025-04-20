//
// AuthViewModel.swift
//  Ilm-quranLearning
//
//  Created by Ayesha Suleman on 16/04/2025.
//
import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage
import UIKit

@MainActor
class AuthViewModel: ObservableObject {
    @Published var username: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""

    @Published var isSignedIn: Bool = false
    @Published var profileImageURL: URL?

    // Field-level validation
    @Published var usernameError: String?
    @Published var emailError: String?
    @Published var passwordError: String?
    @Published var confirmPasswordError: String?

    init() {
        self.isSignedIn = Auth.auth().currentUser != nil
        if isSignedIn {
            Task {
                await loadUserData()
            }
        }
    }

    func register() async {
        guard await validateFields() else { return }

        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let user = result.user

            let userData: [String: Any] = [
                "username": username,
                "email": email,
                "createdAt": FieldValue.serverTimestamp(),
                "profileImageURL": ""
            ]

            try await Firestore.firestore()
                .collection("users")
                .document(user.uid)
                .setData(userData)

            isSignedIn = true
            print("✅ Registered: \(user.uid)")
        } catch {
            handleAuthError(error)
        }
    }

    func login() async {
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            isSignedIn = true
            print("✅ Logged in: \(result.user.uid)")
            await loadUserData()
        } catch {
            handleAuthError(error)
        }
    }

    func logout() {
        try? Auth.auth().signOut()
        isSignedIn = false
        reset()
    }

    func saveProfileImage(_ data: Data?) async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let storageRef = Storage.storage().reference().child("profile_images/\(uid).jpg")

        do {
            if let imageData = data {
                _ = try await storageRef.putDataAsync(imageData)
                let downloadURL = try await storageRef.downloadURL()

                //  Fix: construct dictionary on MainActor
                let update: [String: Any] = await MainActor.run {
                    self.profileImageURL = downloadURL
                    return ["profileImageURL": downloadURL.absoluteString]
                }

                try await Firestore.firestore()
                    .collection("users")
                    .document(uid)
                    .updateData(update)
            } else {
                // Fix for delete case too
                let deleteUpdate: [String: Any] = await MainActor.run {
                    self.profileImageURL = nil
                    return ["profileImageURL": FieldValue.delete()]
                }

                try await Firestore.firestore()
                    .collection("users")
                    .document(uid)
                    .updateData(deleteUpdate)
            }

        } catch {
            print("❌ Failed to save profile image: \(error.localizedDescription)")
        }
    }

    func loadUserData() async {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        do {
            let snapshot = try await Firestore.firestore()
                .collection("users")
                .document(uid)
                .getDocument()

            guard let data = snapshot.data() else { return }

            self.username = data["username"] as? String ?? ""
            self.email = data["email"] as? String ?? ""
            if let urlStr = data["profileImageURL"] as? String {
                self.profileImageURL = URL(string: urlStr)
            }
        } catch {
            print("❌ Failed to load user data: \(error.localizedDescription)")
        }
    }

    private func validateFields() async -> Bool {
        // Reset all errors
        usernameError = nil
        emailError = nil
        passwordError = nil
        confirmPasswordError = nil

        var isValid = true

        if username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            usernameError = "Username is required."
            isValid = false
        }

        if !email.contains("@") || !email.contains(".") {
            emailError = "Enter a valid email address."
            isValid = false
        }

        if password.count < 6 {
            passwordError = "Password must be at least 6 characters."
            isValid = false
        }

        if password != confirmPassword {
            confirmPasswordError = "Passwords do not match."
            isValid = false
        }

        let snapshot = try? await Firestore.firestore()
            .collection("users")
            .whereField("username", isEqualTo: username)
            .getDocuments()

        if let docs = snapshot, !docs.isEmpty {
            usernameError = "Username is already taken."
            isValid = false
        }

        return isValid
    }

    private func handleAuthError(_ error: Error) {
        if let errCode = AuthErrorCode(rawValue: (error as NSError).code) {
            switch errCode {
            case .emailAlreadyInUse:
                emailError = "Email is already registered."
            case .invalidEmail:
                emailError = "Please enter a valid email address."
            case .weakPassword:
                passwordError = "Password must be at least 6 characters."
            case .wrongPassword:
                passwordError = "Incorrect password."
            case .userNotFound:
                emailError = "No account found with this email."
            default:
                emailError = error.localizedDescription
            }
        }
    }

    func reset() {
        username = ""
        email = ""
        password = ""
        confirmPassword = ""
        profileImageURL = nil
        usernameError = nil
        emailError = nil
        passwordError = nil
        confirmPasswordError = nil
    }
}

