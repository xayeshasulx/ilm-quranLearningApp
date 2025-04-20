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
struct Ilm_quranLearningAppApp: App {
    @StateObject private var viewModel = AuthViewModel()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            if viewModel.isSignedIn {
                ContentView()
            } else {
                RegisterView()
            }
        }
    }
}

