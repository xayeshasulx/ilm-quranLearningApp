//
//  WeeklyChallengeStore.swift
//  ilm-quranLearningApp
//
//  Created by Ayesha Suleman on 28/04/2025.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

struct WeeklyChallenge: Identifiable, Hashable {
    var id: String
    var weekNumber: Int
    var question: String
    var answer: String
    var timestamp: Date
    var postText: String
}

final class WeeklyChallengeStore: ObservableObject {
    @Published var weeklyChallenge: WeeklyChallenge?
    private let db = Firestore.firestore()

    init() {
        fetchWeeklyChallenge()
    }

    func save(_ challenge: WeeklyChallenge, completion: @escaping (Bool) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("User isn't authenticated")
            completion(false)
            return
        }

        let data: [String: Any] = [
            "weekNumber": challenge.weekNumber,
            "question": challenge.question,
            "answer": challenge.answer,
            "timestamp": challenge.timestamp,
            "postText": challenge.postText,
            "uid": uid
        ]

        db.collection("weekly_challenges").document("\(uid)_week\(challenge.weekNumber)").setData(data) { error in
            if let error = error {
                print("Error saving weekly challenge:", error.localizedDescription)
                completion(false)
            } else {
                self.fetchWeeklyChallenge()
                completion(true)
            }
        }
    }

    func fetchWeeklyChallenge() {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("User isn't authenticated")
            return
        }

        let weekNumber = Calendar.current.component(.weekOfYear, from: Date())

        db.collection("weekly_challenges")
            .document("\(uid)_week\(weekNumber)")
            .getDocument { document, error in
                if let document = document, document.exists, let data = document.data() {
                    DispatchQueue.main.async {
                        self.weeklyChallenge = WeeklyChallenge(
                            id: document.documentID,
                            weekNumber: data["weekNumber"] as? Int ?? weekNumber,
                            question: data["question"] as? String ?? "",
                            answer: data["answer"] as? String ?? "",
                            timestamp: (data["timestamp"] as? Timestamp)?.dateValue() ?? Date(),
                            postText: data["postText"] as? String ?? ""
                        )
                    }
                }
            }
    }
}
