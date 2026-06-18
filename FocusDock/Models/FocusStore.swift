import Foundation

enum FocusStore {
    private static var folderURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return base.appendingPathComponent("FocusDock", isDirectory: true)
    }

    private static var stateURL: URL {
        folderURL.appendingPathComponent("state.json")
    }

    static func load() -> FocusState {
        do {
            let url = stateURL
            guard FileManager.default.fileExists(atPath: url.path) else {
                return .seeded
            }
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(FocusState.self, from: data)
        } catch {
            print("FocusStore load error:", error)
            return .seeded
        }
    }

    static func save(_ state: FocusState) {
        do {
            try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(state)
            try data.write(to: stateURL, options: [.atomic])
        } catch {
            print("FocusStore save error:", error)
        }
    }
}
