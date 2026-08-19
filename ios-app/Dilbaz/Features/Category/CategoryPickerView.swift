import SwiftUI

struct CategoryPickerView: View {
    let language: GameLanguage
    let onBack: () -> Void

    private let categoryCounts: [WordCategory: Int]

    init(language: GameLanguage, onBack: @escaping () -> Void) {
        self.language = language
        self.onBack = onBack
        if let db = try? WordDatabaseLoader.load() {
            self.categoryCounts = Dictionary(uniqueKeysWithValues: WordCategory.allCases.map { ($0, db.categoryEntries($0).count) })
        } else {
            self.categoryCounts = [:]
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HeroHeaderView(
                title: "Kategori Modu",
                subtitle: "Bir kategori seç, rastgele kelimeyi tahmin et",
                badgeText: "🗂️ \(WordCategory.allCases.count)",
                gradient: DilbazGradient.violet,
                onBack: onBack
            )
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(WordCategory.allCases) { category in
                        NavigationLink(value: category) {
                            CategoryCardView(category: category, wordCount: categoryCounts[category] ?? 0)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
        }
        .background(DilbazColor.background.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}
