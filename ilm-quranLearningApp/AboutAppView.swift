//
//  AboutAppView.swift
//  ilm-quranLearningApp
//
//  Created by Ayesha Suleman on 30/04/2025.
//
import SwiftUI

struct AboutAppView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Top Bar
            ZStack {
                Color(hex: "722345").ignoresSafeArea(edges: .top)
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    .padding(.leading, 16)

                    Spacer()

                    Text("About This App")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(hex: "D4B4AC"))

                    Spacer()
                    Spacer().frame(width: 32)
                }
                .padding(.vertical, 8)
            }
            .frame(height: 56)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                  
                    VStack(alignment: .leading, spacing: 12) {
                        
                        bullet("**Welcome to Ilm! This app is designed to help you build a stronger connection with the Quran by deepening your understanding of its content and teachings.**")
                        bullet("**It follows a micro-learning approach by breaking down the Quran into short, focused sections: verses, grouped ayat, summaries, and more.**")
                        bullet("**Whether you want to learn something new or reflect more deeply, everything is clear and easy to explore - with just 1 swipe at a time ت**")
                    }
                    .padding()
                    .background(Color(hex: "A46A79"))
                    .multilineTextAlignment(.leading)
                    .cornerRadius(16)

                    // What Youll Find Box
                    VStack(alignment: .leading, spacing: 16) {
                        Text("What You'll Find:")
                            .font(.title3)
                            .foregroundColor(Color(hex: "A46A79"))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)

                        bullet("**Key Verses** – Key verses with strong reminders from every Surah.")
                        bullet("**Key Themes & Messages** – A summary of each Surah’s main ideas to help you understand the core messages.")
                        bullet("**Ayat Insights** – Takes you through each Surah, breaking it into sections of Ayats.")
                        bullet("**Surah Overviews** – An overview of each Surah’s purpose and structure.")
                        bullet("**Quranic Supplications** – Duas written in the Quran that you can learn and reflect on.")
                        bullet("**Arabic Words** – Helps you recognise and understand common Arabic words found throughout the Quran.")
                        bullet("**Daily Verse** – Discover a new verse each day when you open the app")
                        bullet("**Weekly Challenges** – A new question each week to help you reflect more deeply and analyse a verse in context.")
                    }
                    .padding()
                    .background(Color(hex: "D4B4AC"))
                    .cornerRadius(16)

                    // How to Use Box
                    VStack(alignment: .leading, spacing: 16) {
                        Text("How to Use the App")
                            .font(.title3)
                            .foregroundColor(Color(hex: "A46A79"))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)

                        bullet("Scroll vertically when exploring posts!")
                        bullet("Visit the **Feed page** for a mix of all post types — it's great for discovering something new.")
                        bullet("Share any post, save it to your favourites, or write a reflection.")
                        bullet("Customise your Arabic font, app appearance, and manage your account from the **Settings** tab.")
                    }
                                .padding()
                                .background(Color(hex: "D4B4AC"))
                                .cornerRadius(16)

               // References Box
               VStack(alignment: .leading, spacing: 16) {
                   Text("References")
                       .font(.title3)
                       .foregroundColor(Color(hex: "A46A79"))
                       .multilineTextAlignment(.center)
                       .frame(maxWidth: .infinity)

                   bullet("***Key Verses and Key Themes and Messages:*** Banna, S.H. (2022) *Journey through the Quran: An overview of all 114 chapters.* Claritas Books.")
                   bullet("***Quranic Supplications:*** Duas, A.A. (2019). *The 40 Rabbana Duas (Best Quranic Duas).* Available at: https://myislam.org/40-rabbana-dua-best-quranic-dua/ [Accessed 6 May 2025]")
                   bullet("***Arabic Words:*** Abdulraheem, A. (n.d.). *125 Quranic Words.* Available at: https://download.understandquran.com/fileadmin/user_upload/courses/short/English_2020/C-1_125_Words_English.pdf [Accessed 6 May 2025]")
                   bullet("***Surah Overviews and Ayat Insights:*** Theislaminstitute.com. (2023). Quran Blueprints. [online] Available at: https://www.theislaminstitute.com/quran-blueprints/ [Accessed 6 May 2025].")
               }
               .padding()
               .background(Color(hex: "D4B4AC"))
               .cornerRadius(16)
           }
           .padding()
       }
       .background(Color(.systemBackground))
   }
   .navigationBarHidden(true)
}

    @ViewBuilder
    func bullet(_ text: String) -> some View {
       HStack(alignment: .top, spacing: 8) {
           Text("•")
               .foregroundColor(.primary)
           Text(LocalizedStringKey(text))
               .foregroundColor(.primary)
       }
    }
}
