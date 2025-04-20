//
//  RegisterView.swift
//  Ilm-quranLearning
//
//  Created by Ayesha Suleman on 16/04/2025.
//
import SwiftUI

struct RegisterView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var isPasswordVisible = false
    @State private var isConfirmPasswordVisible = false
    @State private var showLogin = false

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 20) {
                    Image("app_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 100)
                        .padding(.top, 40)

                    Text("Let’s create your account")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)

                    Text("Begin your path to learning")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))

                    Group {
                        inputField("Username", text: $viewModel.username, error: viewModel.usernameError)
                        inputField("Email", text: $viewModel.email, error: viewModel.emailError, keyboard: .emailAddress)

                        VStack(spacing: 4) {
                            passwordField("Password", text: $viewModel.password, isVisible: $isPasswordVisible)
                            if let error = viewModel.passwordError {
                                Text(error)
                                    .foregroundColor(.red)
                                    .font(.caption)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }

                        VStack(spacing: 4) {
                            passwordField("Confirm Password", text: $viewModel.confirmPassword, isVisible: $isConfirmPasswordVisible)
                            if let error = viewModel.confirmPasswordError {
                                Text(error)
                                    .foregroundColor(.red)
                                    .font(.caption)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }

                    Button(action: {
                        Task {
                            await viewModel.register()
                            if viewModel.isSignedIn {
                                showLogin = true
                            }
                        }
                    }) {
                        Text("Sign Up")
                            .frame(width: 200)
                            .padding()
                            .background(Color(hex: "A46A79"))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }

                    Divider()
                        .background(.white.opacity(0.4))
                        .padding(.vertical, 10)

                    HStack {
                        Text("Already have an account?")
                            .foregroundColor(.white.opacity(0.8))
                        Button("Log in here") {
                            showLogin = true
                        }
                        .foregroundColor(.blue)
                    }
                    .padding(.bottom, 30)
                }
                .padding()
                .frame(minHeight: geometry.size.height)
            }
            .background(Color(hex: "722345"))
            .ignoresSafeArea()
        }
        // ✅ Prevent back swipe
        .fullScreenCover(isPresented: $showLogin) {
            LoginView()
        }
    }

    func inputField(_ placeholder: String, text: Binding<String>, error: String?, keyboard: UIKeyboardType = .default) -> some View {
        VStack(spacing: 4) {
            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .autocapitalization(.none)
                .padding()
                .background(Color.white)
                .cornerRadius(8)
                .foregroundColor(.black)

            if let error = error {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    func passwordField(_ placeholder: String, text: Binding<String>, isVisible: Binding<Bool>) -> some View {
        HStack {
            Group {
                if isVisible.wrappedValue {
                    TextField(placeholder, text: text)
                } else {
                    SecureField(placeholder, text: text)
                }
            }
            .textContentType(.oneTimeCode)
            .autocapitalization(.none)
            .disableAutocorrection(true)
            .foregroundColor(.black)

            Button(action: { isVisible.wrappedValue.toggle() }) {
                Image(systemName: isVisible.wrappedValue ? "eye.slash" : "eye")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(8)
    }
}


