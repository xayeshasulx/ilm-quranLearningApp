//
//  AppearanceManager.swift
//  ilm-quranLearningApp
//
//  Created by Ayesha Suleman on 29/04/2025.
//
import SwiftUI


class AppearanceManager: ObservableObject {
    @AppStorage("selectedAppearance") var selectedAppearanceRawValue: String = "system" {
        didSet {
            switch selectedAppearanceRawValue {
            case "light": selectedAppearance = .light
            case "dark": selectedAppearance = .dark
            default: selectedAppearance = nil
            }
        }
    }
    @Published var selectedAppearance: ColorScheme? = nil
    init() {
        switch selectedAppearanceRawValue {
        case "light": selectedAppearance = .light
        case "dark": selectedAppearance = .dark
        default: selectedAppearance = nil
        }
    }
}

