//
//  WeeklyChallengeView.swift
//  Ilm
//
//  Created by Ayesha Suleman on 12/04/2025.
//
import SwiftUI

struct WeeklyChallengeView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var weeklyChallengeStore: WeeklyChallengeStore
    @EnvironmentObject var reflectionsStore: ReflectionsStore

    struct ChallengeContent {
        let postText: String
        let question: String
    }

    private let challenges: [ChallengeContent] = [ // Questions x
        ChallengeContent(
            postText: """
2:255 | Ayat-ul Kursi: The greatest verse in the Quran

ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلۡحَيُّ ٱلۡقَيُّومُۚ لَا تَأۡخُذُهُۥ سِنَةٞ وَلَا نَوۡمٞۚ لَّهُۥ مَا فِي ٱلسَّمَٰوَٰتِ وَمَا فِي ٱلۡأَرۡضِۗ مَن ذَا ٱلَّذِي يَشۡفَعُ عِندَهُۥٓ إِلَّا بِإِذۡنِهِۦۚ يَعۡلَمُ مَا بَيۡنَ أَيۡدِيهِمۡ وَمَا خَلۡفَهُمۡۖ وَلَا يُحِيطُونَ بِشَيۡءٖ مِّنۡ عِلۡمِهِۦٓ إِلَّا بِمَا شَآءَۚ وَسِعَ كُرۡسِيُّهُ ٱلسَّمَٰوَٰتِ وَٱلۡأَرۡضَۖ وَلَا يَـُٔودُهُۥ حِفۡظُهُمَاۚ وَهُوَ ٱلۡعَلِيُّ ٱلۡعَظِيمُ

Allahu la ilaha illa huwa alhayyu alqayyoomu la takhuthuhu sinatun wala nawmun lahu ma fee assamawati wama fee alardi man tha allathee yashfaAAu AAindahu illa biithnihi yaAAlamu ma bayna aydeehim wama khalfahum wala yuheetoona bishayin min AAilmihi illa bima shaa wasiAAa kursiyyuhu assamawati walarda wala yaooduhu hifthuhuma wahuwa alAAaliyyu alAAatheem

Allah - there is no deity except Him, the Ever-Living, the Sustainer of [all] existence. Neither drowsiness overtakes Him nor sleep. To Him belongs whatever is in the heavens and whatever is on the earth. Who is it that can intercede with Him except by His permission? He knows what is [presently] before them and what will be after them, and they encompass not a thing of His knowledge except for what He wills. His Kursi extends over the heavens and the earth, and their preservation tires Him not. And He is the Most High, the Most Great.

""",
            question: "Why is Ayat-ul Kursi known as the greatest verse in the Quran?"
        ),
        ChallengeContent(
            postText: """
50:16 | Allah is closer to man than his jugular vein

وَلَقَدۡ خَلَقۡنَا ٱلۡإِنسَٰنَ وَنَعۡلَمُ مَا تُوَسۡوِسُ بِهِۦ نَفۡسُهُۥۖ وَنَحۡنُ أَقۡرَبُ إِلَيۡهِ مِنۡ حَبۡلِ ٱلۡوَرِيدِ

Walaqad khalaqna alinsana wanaAAlamu ma tuwaswisu bihi nafsuhu wanahnu aqrabu ilayhi min habli alwareed

And We have already created man and know what his soul whispers to him, and We are closer to him than [his] jugular vein

""",
            question: "By researching into tafsir on this verse, what does it mean by Allah is closer to a person than their jugular vein?"
        ),
        ChallengeContent(
            postText: """
39:53 | Allah’s Vast Forgiveness

قُلۡ يَٰعِبَادِيَ ٱلَّذِينَ أَسۡرَفُواْ عَلَىٰٓ أَنفُسِهِمۡ لَا تَقۡنَطُواْ مِن رَّحۡمَةِ ٱللَّهِۚ إِنَّ ٱللَّهَ يَغۡفِرُ ٱلذُّنُوبَ جَمِيعًاۚ إِنَّهُۥ هُوَ ٱلۡغَفُورُ ٱلرَّحِيمُ

Qul ya-AAibadiya allatheena asrafoo AAala anfusihim la taqnatoo min rahmati Allahi inna Allaha yaghfiru aththunooba jameeAAan innahu huwa alghafooru arraheem

Say, O My servants who have transgressed against themselves [by sinning], do not despair of the mercy of Allah. Indeed, Allah forgives all sins. Indeed, it is He who is the Forgiving, the Merciful.

""",
            question: "This verse teaches that no matter how great a person's sins are, Allah’s mercy is always open to sincere repentance. What other verses in the Qur'an also emphasize Allah’s forgiveness?"
        )
    ]

    private var currentChallenge: ChallengeContent {
        let weekOfYear = Calendar.current.component(.weekOfYear, from: Date())
        return challenges[weekOfYear % challenges.count]
    }

    @State private var bodyText: String = ""
    @State private var isSaving: Bool = false
    @State private var showError: Bool = false

    var body: some View {
        ZStack(alignment: .top) {
            Color(.systemBackground).ignoresSafeArea() // CHANGED

            VStack(spacing: 0) {
                // Top Bar
                ZStack {
                    Color(hex: "722345")
                        .ignoresSafeArea(edges: .top)

                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                        .padding(.leading, 16)

                        Spacer()

                        Text("Weekly Challenge")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hex: "D4B4AC"))

                        Spacer()
                        Spacer().frame(width: 32)
                    }
                    .padding(.vertical, 8)
                }
                .frame(height: 56)

                // ScrollView Content
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Post:")
                                .font(.footnote)
                                .foregroundColor(.secondary)

                            Text(currentChallenge.postText)
                                .padding()
                                .background(Color(hex: "D4B4AC"))
                                .cornerRadius(8)
                                .padding(.bottom, 16)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Weekly Challenge Question:")
                                .font(.footnote)
                                .foregroundColor(.secondary)

                            Text(currentChallenge.question)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .padding(.bottom, 8)
                        }

                        Divider()
                            .padding(.vertical, 8)

                        ZStack(alignment: .topLeading) {
                            if bodyText.isEmpty {
                                Text("Type your answer here...")
                                    .foregroundColor(.gray)
                                    .font(.title2)
                                    .padding(.horizontal, 6)
                                    .padding(.top, 10)
                            }
                            TextEditor(text: $bodyText)
                                .font(.body)
                                .padding(.horizontal, 4)
                                .padding(.top, 8)
                                .opacity(bodyText.isEmpty ? 0.85 : 1)
                        }
                        .frame(minHeight: 200)

                        HStack {
                            Button(action: saveChallenge) {
                                if isSaving {
                                    ProgressView()
                                        .frame(width: 300)
                                        .padding()
                                        .background(Color(hex: "A46A79"))
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                } else {
                                    Text("Save Answer")
                                        .frame(width: 300)
                                        .padding()
                                        .background(Color(hex: "A46A79"))
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }
                            }
                            .disabled(isSaving)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 30)
                    }
                    .padding()
                }
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if let savedChallenge = weeklyChallengeStore.weeklyChallenge {
                bodyText = savedChallenge.answer
            }
        }
        .alert("Failed to save answer.", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        }
    }

    private func saveChallenge() {
        isSaving = true
        let weekOfYear = Calendar.current.component(.weekOfYear, from: Date())
        let newWeeklyChallenge = WeeklyChallenge(
            id: weeklyChallengeStore.weeklyChallenge?.id ?? UUID().uuidString,
            weekNumber: weekOfYear,
            question: currentChallenge.question,
            answer: bodyText.trimmingCharacters(in: .whitespacesAndNewlines),
            timestamp: Date(),
            postText: currentChallenge.postText
        )
        weeklyChallengeStore.save(newWeeklyChallenge) { success in
            if success {  // save into reflections
                let newReflection = Reflection(
                    id: newWeeklyChallenge.id,
                    title: newWeeklyChallenge.question,
                    body: newWeeklyChallenge.answer,
                    timestamp: newWeeklyChallenge.timestamp,
                    sourceText: newWeeklyChallenge.postText
                )
                reflectionsStore.save(newReflection) { success in
                    isSaving = false
                    success ? dismiss() : (showError = true)
                }
            }
            else {
                isSaving = false
                showError = true
            }
        }
    }
}







