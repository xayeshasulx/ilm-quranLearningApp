//
// AuthViewModel.swift
//  Ilm-quranLearning
//
//  Created by Ayesha Suleman on 16/04/2025.
//
import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
class AuthViewModel: ObservableObject {
    @Published var username: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""

    @Published var isSignedIn: Bool = false
    @Published var usernameError: String?
    @Published var emailError: String?
    @Published var passwordError: String?
    @Published var confirmPasswordError: String?

    init() {
        self.isSignedIn = Auth.auth().currentUser != nil
        if isSignedIn {
            Task { await loadUserData() }
        }
    }

    //  Register
    func register() async {
        guard await validateFields() else { return }

        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let user = result.user

            let userData: [String: Any] = [
                "username": username,
                "email": email,
                "createdAt": FieldValue.serverTimestamp()
            ]

            try await Firestore.firestore()
                .collection("users")
                .document(user.uid)
                .setData(userData)

            isSignedIn = true
            await loadUserData()
            print("Registered user: \(user.uid)")
        } catch {
            handleAuthError(error)
        }
    }

    // Login
    func login() async {
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            isSignedIn = true
            await loadUserData()
            print("Logged in user: \(result.user.uid)")
        } catch {
            handleAuthError(error)
        }
    }

    // Logout
    func logout() {
        try? Auth.auth().signOut()
        isSignedIn = false
        reset()
    }

    // Load User Data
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
        } catch {
            print("Failed to load user data: \(error.localizedDescription)")
        }
    }

    func updateUserDetails(newUsername: String, newEmail: String) async {
        guard let user = Auth.auth().currentUser else {
            emailError = "User not found."
            return
        }

        usernameError = nil
        emailError = nil

        let trimmedUsername = newUsername.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = newEmail.trimmingCharacters(in: .whitespacesAndNewlines)

        var updates: [String: Any] = [:]
        var isValid = true

        // Username validation
        if trimmedUsername.isEmpty {
            usernameError = "Username is required."
            isValid = false
        } else if trimmedUsername != username {
            do {
                let usernameSnapshot = try await Firestore.firestore()
                    .collection("users")
                    .whereField("username", isEqualTo: trimmedUsername)
                    .getDocuments()

                if !usernameSnapshot.isEmpty {
                    usernameError = "Username is already taken."
                    isValid = false
                } else {
                    updates["username"] = trimmedUsername
                }
            } catch {
                usernameError = "Username is already taken."
                isValid = false
            }
        }

        // Email validation
        if trimmedEmail.isEmpty {
            emailError = "Email is required."
            isValid = false
        } else if !trimmedEmail.contains("@") || !trimmedEmail.contains(".") {
            emailError = "Enter a valid email address."
            isValid = false
        } else if trimmedEmail != email {
            do {
                let emailSnapshot = try await Firestore.firestore()
                    .collection("users")
                    .whereField("email", isEqualTo: trimmedEmail)
                    .getDocuments()

                if !emailSnapshot.isEmpty {
                    emailError = "Email is already taken."
                    isValid = false
                } else {
                    updates["email"] = trimmedEmail
                }
            } catch {
                emailError = "Email is already taken."
                isValid = false
            }
        }

        // Only attempt Firestore update if valid and something has changed
        if !isValid || updates.isEmpty {
            return
        }

        do {
            try await Firestore.firestore()
                .collection("users")
                .document(user.uid)
                .updateData(updates)

            await MainActor.run {
                if let u = updates["username"] as? String { self.username = u }
                if let e = updates["email"] as? String { self.email = e }
            }

            print(" User details updated.")

        } catch {
            await MainActor.run {
                emailError = "Failed to update user info in database."
            }
        }
    }



// error stuff 


    // validate fields :p
    private func validateFields() async -> Bool {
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

    // Error handling
    private func handleAuthError(_ error: Error) {
        if let errCode = AuthErrorCode(rawValue: (error as NSError).code) {
            switch errCode {
            case .emailAlreadyInUse:
                emailError = "Email is already taken."
            case .invalidEmail:
                emailError = "Please enter a valid email address."
            case .weakPassword:
                passwordError = "Password must be at least 6 characters."
            case .wrongPassword:
                passwordError = "Incorrect password."
            case .userNotFound:
                emailError = "No account found with this email."
            default:
                passwordError = "Something went wrong. Please try again."
            }
        } else {
            passwordError = "An unexpected error occurred."
        }
    }

    //  Reset
    func reset() {
        username = ""
        email = ""
        password = ""
        confirmPassword = ""
        usernameError = nil
        emailError = nil
        passwordError = nil
        confirmPasswordError = nil
    }
}




