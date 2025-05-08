//
//  SettingsView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 23/03/2025.
//
import SwiftUI
import PhotosUI
import FirebaseAuth

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: AuthViewModel
    @EnvironmentObject var profileImageManager: ProfileImageManager
    @State private var showLogin = false
    @State private var selectedImage: PhotosPickerItem? = nil
    @State private var profileImage: Image? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Top Bar xx
                ZStack {
                    Color(hex: "722345").ignoresSafeArea()
                    HStack {
                        Spacer()
                        Text("Settings")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hex: "D4B4AC"))
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
                .frame(height: 56)

                ScrollView {
                    VStack(spacing: 16) { 
                        // Profile Image Section xx
                        profileImageSection

                        if !viewModel.username.isEmpty {
                            Text("As-salamu alaykum, \(viewModel.username)")
                                .font(.headline)
                                .foregroundColor(Color(.label))
                                .padding(.top, 8)
                        }

                        // Links xx
                        settingsLink(title: "Update Account Details", destination: UpdateDetailsView())
                        settingsLink(title: "Update Password", destination: UpdatePasswordView())
                        settingsLink(title: "App Appearance", destination: AppearanceSelectionView())
                        settingsLink(title: "Arabic Text Display", destination: ArabicFontSelectionView())
                        settingsLink(title: "About This App", destination: AboutAppView())

                        // Logout Button xx
                        Button("Log Out") {
                            viewModel.logout()
                            showLogin = true
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(hex: "A46A79"))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .padding(.horizontal, 20)
                    }
                    .padding()
                }
            }
            .background(Color(.systemBackground).ignoresSafeArea())
            .fullScreenCover(isPresented: $showLogin) {
                LoginView()
            }
            .navigationBarHidden(true)
            .task {
                await profileImageManager.fetchProfileImage()
                await viewModel.loadUserData()
            }
        }
    }

    
    @ViewBuilder
    func settingsLink<T: View>(title: String, destination: T) -> some View {
        NavigationLink(destination: destination) {
            HStack {
                Text(title)
                    .foregroundColor(.black)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color(hex: "D4B4AC"))
            .cornerRadius(12)
        }
    }

    @ViewBuilder
    var profileImageSection: some View {
        ZStack(alignment: .bottomTrailing) {
            if let image = profileImage {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
            } else if let url = profileImageManager.profileImageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView().frame(width: 120, height: 120)
                    case .success(let img):
                        img.resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                    default:
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .foregroundColor(.gray.opacity(0.6))
                            .frame(width: 120, height: 120)
                    }
                }
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .foregroundColor(.gray.opacity(0.6))
                    .frame(width: 120, height: 120)
            }

            PhotosPicker(selection: $selectedImage, matching: .images) {
                Image(systemName: "camera")
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Color(hex: "A46A79"))
                    .clipShape(Circle())
            }
            .onChange(of: selectedImage) {
                Task {
                    if let data = try? await selectedImage?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        await MainActor.run {
                            profileImage = Image(uiImage: uiImage)
                        }
                        await profileImageManager.uploadProfileImage(data)
                    }
                }
            }
        }
        .padding(.top, 32)
    }
}


