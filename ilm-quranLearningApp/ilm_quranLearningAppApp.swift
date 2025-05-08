//
//  ilm_quranLearningAppApp.swift
//  ilm-quranLearningApp
//
//  Created by Ayesha Suleman on 20/04/2025.
//
import SwiftUI
import FirebaseCore
import FirebaseAuth

@main
struct IlmQuranLearningApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var reflectionsStore = ReflectionsStore()
    @StateObject private var weeklyChallengeStore = WeeklyChallengeStore()
    @StateObject private var profileImageManager = ProfileImageManager()
    @StateObject private var appearanceManager = AppearanceManager()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            if authViewModel.isSignedIn {
                ContentView()
                    .preferredColorScheme(appearanceManager.selectedAppearance)
                    .environmentObject(authViewModel)
                    .environmentObject(reflectionsStore)
                    .environmentObject(weeklyChallengeStore)
                    .environmentObject(profileImageManager)
                    .environmentObject(appearanceManager)
            } else {
                RegisterView()
                    .preferredColorScheme(appearanceManager.selectedAppearance) 
                    .environmentObject(authViewModel)
                    .environmentObject(profileImageManager)
                    .environmentObject(appearanceManager)
            }
        }
    }
}




