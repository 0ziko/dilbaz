import SwiftUI

/// Faz 0 — çoklu platform adaptif yerleşim temeli.
/// Dar ekran (iPhone, split iPad) -> tek sütun NavigationStack.
/// Geniş ekran (iPad tam ekran, Mac Catalyst) -> NavigationSplitView.
struct AdaptiveRootView: View {
    let language: GameLanguage
    let onChangeLanguage: () -> Void

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        Group {
            if horizontalSizeClass == .compact {
                NarrowRootView(language: language, onChangeLanguage: onChangeLanguage)
            } else {
                WideRootView(language: language, onChangeLanguage: onChangeLanguage)
            }
        }
    }
}

private struct NarrowRootView: View {
    let language: GameLanguage
    let onChangeLanguage: () -> Void

    var body: some View {
        NavigationStack {
            DilHubView(language: language, onBack: onChangeLanguage)
                .navigationDestination(for: DilHubMode.self) { mode in
                    switch mode {
                    case .dailyClassic:
                        DailyClassicGameView(language: language) { }
                    case .category:
                        CategoryPickerView(language: language) { }
                    default:
                        ContentUnavailableView(mode.rawValue, systemImage: mode.iconName)
                    }
                }
                .navigationDestination(for: WordCategory.self) { category in
                    CategoryGameView(language: language, category: category) { }
                }
        }
    }
}

private struct WideRootView: View {
    let language: GameLanguage
    let onChangeLanguage: () -> Void

    @State private var selectedMode: DilHubMode? = .dailyClassic
    @State private var showDailyGame = false
    @State private var selectedCategory: WordCategory?

    var body: some View {
        NavigationSplitView {
            List(DilHubMode.allCases, selection: $selectedMode) { mode in
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(mode.gradient)
                            .frame(width: 30, height: 30)
                        Image(systemName: mode.iconName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Text(mode.rawValue)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                }
                .tag(mode)
            }
            .listStyle(.sidebar)
            .navigationTitle("Dilbaz")
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    Button("Dil Değiştir", action: onChangeLanguage)
                }
            }
        } detail: {
            switch selectedMode {
            case .dailyClassic:
                if showDailyGame {
                    DailyClassicGameView(language: language) { showDailyGame = false }
                } else {
                    DailyHeroCardView { showDailyGame = true }
                }
            case .category:
                if let selectedCategory {
                    CategoryGameView(language: language, category: selectedCategory) { self.selectedCategory = nil }
                } else {
                    CategoryGridView(language: language) { category in selectedCategory = category }
                }
            case .some(let mode):
                ContentUnavailableView(mode.rawValue, systemImage: mode.iconName)
            case .none:
                ContentUnavailableView("Bir mod seç", systemImage: "hand.tap")
            }
        }
        .onChange(of: selectedMode) { _, _ in
            showDailyGame = false
            selectedCategory = nil
        }
    }
}

/// Geniş ekran (Mac Catalyst / iPad) için Kategori Modu seçim ızgarası.
/// Dar ekrandaki `CategoryPickerView`'dan farklı olarak NavigationLink değil,
/// doğrudan kapanış (closure) ile seçim bildirir çünkü NavigationSplitView'da
/// ayrı bir push mekanizması yok, detay paneli doğrudan değişiyor.
private struct CategoryGridView: View {
    let language: GameLanguage
    let onSelectCategory: (WordCategory) -> Void

    private let categoryCounts: [WordCategory: Int]

    init(language: GameLanguage, onSelectCategory: @escaping (WordCategory) -> Void) {
        self.language = language
        self.onSelectCategory = onSelectCategory
        if let db = try? WordDatabaseLoader.load() {
            self.categoryCounts = Dictionary(uniqueKeysWithValues: WordCategory.allCases.map { ($0, db.categoryEntries($0).count) })
        } else {
            self.categoryCounts = [:]
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ForEach(WordCategory.allCases) { category in
                    Button {
                        onSelectCategory(category)
                    } label: {
                        CategoryCardView(category: category, wordCount: categoryCounts[category] ?? 0)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(36)
        }
        .background(DilbazColor.background.ignoresSafeArea())
    }
}
