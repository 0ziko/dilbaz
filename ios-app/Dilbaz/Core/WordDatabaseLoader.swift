import Foundation

enum WordDatabaseError: Error {
    case resourceNotFound
}

enum WordDatabaseLoader {
    private static var cached: WordDatabase?

    static func load() throws -> WordDatabase {
        if let cached { return cached }
        guard let url = Bundle.main.url(forResource: "word_db", withExtension: "json") else {
            throw WordDatabaseError.resourceNotFound
        }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let database = try decoder.decode(WordDatabase.self, from: data)
        cached = database
        return database
    }
}
