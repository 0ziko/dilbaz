import SwiftUI

/// Kategori Modu'nda seçilebilen sabit kategoriler. rawValue'lar word_db.json
/// içindeki "categories" sözlüğünün anahtarlarıyla birebir eşleşir.
enum WordCategory: String, CaseIterable, Identifiable, Hashable {
    case hayvanlar
    case bitkiler
    case mutfakGerecleri = "mutfak_gerecleri"
    case elAletleri = "el_aletleri"
    case renkler

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .hayvanlar: return "Hayvanlar"
        case .bitkiler: return "Bitkiler"
        case .mutfakGerecleri: return "Mutfak Gereçleri"
        case .elAletleri: return "El Aletleri"
        case .renkler: return "Renkler"
        }
    }

    var emoji: String {
        switch self {
        case .hayvanlar: return "🐾"
        case .bitkiler: return "🌿"
        case .mutfakGerecleri: return "🍳"
        case .elAletleri: return "🔨"
        case .renkler: return "🎨"
        }
    }

    var iconName: String {
        switch self {
        case .hayvanlar: return "pawprint.fill"
        case .bitkiler: return "leaf.fill"
        case .mutfakGerecleri: return "fork.knife"
        case .elAletleri: return "hammer.fill"
        case .renkler: return "paintpalette.fill"
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .hayvanlar: return DilbazGradient.teal
        case .bitkiler: return DilbazGradient.gold
        case .mutfakGerecleri: return DilbazGradient.orange
        case .elAletleri: return DilbazGradient.violet
        case .renkler: return DilbazGradient.pink
        }
    }
}
