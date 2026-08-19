import SwiftUI

struct CategoryGameView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var session: GameSession
    @State private var currentPuzzleId: String
    private let db: WordDatabase
    private let language: GameLanguage
    private let category: WordCategory
    let onBack: () -> Void

    @State private var isGuessInputVisible = false
    @State private var guessText = ""
    @State private var revealedHint: String?
    @State private var guessErrorMessage: String?

    init(language: GameLanguage, category: WordCategory, onBack: @escaping () -> Void) {
        self.language = language
        self.category = category
        self.onBack = onBack
        let loadedDb = try! WordDatabaseLoader.load()
        self.db = loadedDb
        guard let puzzle = loadedDb.randomCategoryPuzzle(category) else {
            fatalError("'\(category.rawValue)' kategorisinde kelime bulunamadı — word_db.json eksik veya bozuk")
        }
        _session = State(initialValue: GameSession(puzzle: puzzle, language: language))
        _currentPuzzleId = State(initialValue: puzzle.id)
    }

    private var difficultyTier: DifficultyTier { DifficultyTier.forLetterCount(session.puzzle.letterCount) }
    private var endMessage: String {
        if let definition = session.puzzle.definition {
            return "\"\(session.puzzle.text)\" — \(definition)"
        }
        return session.puzzle.text
    }

    var body: some View {
        VStack(spacing: 0) {
            HeroHeaderView(
                title: category.displayName,
                subtitle: "\(session.puzzle.letterCount) harf · \(difficultyTier.rawValue)",
                badgeText: session.status == .lost ? "💔 Bozuldu" : category.emoji,
                gradient: session.status == .lost ? DilbazGradient.muted : category.gradient,
                onBack: handleBack
            )
            ScrollView {
                VStack(spacing: 14) {
                    Text("KELİME")
                        .font(.system(size: 9.5, weight: .bold, design: .rounded))
                        .tracking(1.0)
                        .foregroundStyle(DilbazColor.textMuted)

                    LetterGridView(
                        segments: session.displaySegments,
                        fillGradient: session.status == .lost ? DilbazGradient.muted : category.gradient
                    )
                        .padding(.horizontal, 16)

                    if case .incorrect(let positions) = session.lastWordGuessFeedback, let guessedWord = session.lastGuessedWord, session.status == .playing {
                        WordleFeedbackStripView(guessedWord: guessedWord, positions: positions)
                    }

                    if session.status == .playing {
                        LivesPillView(remaining: session.remainingLives, total: session.totalLives)

                        if isGuessInputVisible {
                            GuessInputRowView(text: $guessText) {
                                let strippedGuess = guessText.replacingOccurrences(of: " ", with: "")
                                guard strippedGuess.count == session.puzzle.letterCount else {
                                    guessErrorMessage = "Tam olarak \(session.puzzle.letterCount) harf yazmalısın (boşluksuz)."
                                    return
                                }
                                guessErrorMessage = nil
                                session.guessFullWord(guessText)
                                guessText = ""
                                isGuessInputVisible = false
                            }
                            if let guessErrorMessage {
                                Text(guessErrorMessage)
                                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                                    .foregroundStyle(DilbazColor.pink2)
                            }
                        } else {
                            Button {
                                isGuessInputVisible = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "pencil")
                                    Text("Kelimeyi Tahmin Et")
                                }
                                .font(.system(size: 13.5, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(DilbazGradient.orange)
                                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                            }
                        }

                        HintButtonView(state: hintState) {
                            revealedHint = session.useHint()
                        }

                        if let revealedHint {
                            Text("İpucu: \(revealedHint)")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(DilbazColor.pink2)
                                .multilineTextAlignment(.center)
                                .padding(9)
                                .background(DilbazColor.pink1.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(DilbazColor.pink1, lineWidth: 1))
                        }

                        KeyboardView(
                            layout: .layout(for: session.language),
                            language: session.language,
                            keyStates: session.keyStates
                        ) { letter in
                            session.guessLetter(letter)
                        }
                        .frame(height: 150)
                    } else {
                        EndStateCardView(isWin: session.status == .won, message: endMessage)

                        HStack(spacing: 10) {
                            Button(action: startNewRound) {
                                HStack(spacing: 6) {
                                    Image(systemName: "arrow.clockwise")
                                    Text("Yeni Kelime")
                                }
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(category.gradient)
                                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                            }
                            Button(action: handleBack) {
                                HStack(spacing: 6) {
                                    Image(systemName: "square.grid.2x2")
                                    Text("Kategori Değiştir")
                                }
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(DilbazColor.textDark)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(Color(hex: 0xE7E4F4), lineWidth: 1))
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 20)
            }
        }
        .background(DilbazColor.background.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var hintState: HintButtonState {
        if session.hintUsed { return .used }
        if session.isHintAvailable { return .active }
        return .locked(remainingWrongGuesses: max(0, 3 - session.wrongLetterGuessCount))
    }

    private func startNewRound() {
        let nextPuzzle = db.randomCategoryPuzzle(category, excluding: currentPuzzleId) ?? session.puzzle
        currentPuzzleId = nextPuzzle.id
        session = GameSession(puzzle: nextPuzzle, language: language)
        isGuessInputVisible = false
        guessText = ""
        revealedHint = nil
        guessErrorMessage = nil
    }

    private func handleBack() {
        onBack()
        dismiss()
    }
}
