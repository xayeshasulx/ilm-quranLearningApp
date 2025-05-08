//
//  ProfileImageManager.swift
//  ilm-quranLearningApp
//
//  Created by Ayesha Suleman on 29/04/2025.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage
import UIKit

@MainActor
class ProfileImageManager: ObservableObject {
    @Published var profileImageURL: URL?

    func uploadProfileImage(_ data: Data?) async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let storageRef = Storage.storage()
            .reference()
            .child("profile_images/\(uid).jpg")
        do {
            if let imageData = data {
                _ = try await storageRef.putDataAsync(imageData)
                let downloadURL = try await storageRef.downloadURL()

                await MainActor.run {
                    self.profileImageURL = downloadURL
                }

                try await Firestore.firestore()
                    .collection("profile_pictures")
                    .document(uid)
                    .setData(["imageURL": downloadURL.absoluteString])

                print("profile pic added .")
            } else {
                try await storageRef.delete()

                try await Firestore.firestore()
                    .collection("profile_pictures")
                    .document(uid)
                    .delete()

                await MainActor.run {
                    self.profileImageURL = nil
                }

                print("profile pic removed.")
            }
        } catch {
            print("failed to upload or remove profile pic: \(error.localizedDescription)")
        }
    }

    func fetchProfileImage() async {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        do {
            let snapshot = try await Firestore.firestore()
                .collection("profile_pictures")
                .document(uid)
                .getDocument()

            if let data = snapshot.data(), let urlString = data["imageURL"] as? String {
                self.profileImageURL = URL(string: urlString)
            }
        } catch {
            print("failed to get profile image: \(error.localizedDescription)")
        }
    }
}
