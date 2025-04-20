//
// login page
//
import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var isPasswordVisible = false
    @State private var showRegister = false
    @State private var showMainApp = false

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 20) {
                    Image("app_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 100)
                        .padding(.top, 40)

                    Text("Sign in to your account")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)

                    Text("Continue your learning journey")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))

                    // Email
                    VStack(spacing: 4) {
                        TextField("Email", text: $viewModel.email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(8)
                            .foregroundColor(.black)

                        if let error = viewModel.emailError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    // Password
                    VStack(spacing: 4) {
                        HStack {
                            Group {
                                if isPasswordVisible {
                                    TextField("Password", text: $viewModel.password)
                                } else {
                                    SecureField("Password", text: $viewModel.password)
                                }
                            }
                            .textContentType(.oneTimeCode)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                            .foregroundColor(.black)

                            Button(action: {
                                isPasswordVisible.toggle()
                            }) {
                                Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(8)

                        if let error = viewModel.passwordError {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    // Login button
                    Button(action: {
                        Task {
                            await viewModel.login()
                            if viewModel.isSignedIn {
                                showMainApp = true
                            }
                        }
                    }) {
                        Text("Login")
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
                        Text("Don’t have an account?")
                            .foregroundColor(.white.opacity(0.8))
                        Button("Sign up here") {
                            showRegister = true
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
        .fullScreenCover(isPresented: $showRegister) {
            RegisterView()
        }
        .fullScreenCover(isPresented: $showMainApp) {
            ContentView()
        }
    }
}


#Preview {
    NavigationView {
        LoginView()
    }
}



