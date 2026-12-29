import Foundation

/// Local persistence for rounds and custom courses (UserDefaults JSON strings, same keys
/// as the Android app: "rounds" and "courses_v1").
final class GolfStore: ObservableObject {
    @Published var rounds: [GolfRound] {
        didSet { persistRounds() }
    }
    @Published var savedCourses: [SavedCourse] {
        didSet { persistCourses() }
    }

    private let defaults: UserDefaults
    private static let roundsKey = "rounds"
    private static let coursesKey = "courses_v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let loadedRounds = GolfStore.loadRounds(from: defaults)
        let loadedCourses = GolfStore.loadCourses(from: defaults)
        self.rounds = loadedRounds
        self.savedCourses = GolfStore.mergeCourses(userCourses: loadedCourses)
    }

    // MARK: - Mutations

    /// Adds a new round at the top of the list and keeps the most recent 20.
    func addRound(_ round: GolfRound) {
        var updated = [round] + rounds
        if updated.count > 20 { updated = Array(updated.prefix(20)) }
        rounds = updated
    }

    func deleteRound(at index: Int) {
        guard rounds.indices.contains(index) else { return }
        rounds.remove(at: index)
    }

    /// Saves a custom course (moved to the front, de-duplicated case-insensitively, max 50).
    func upsertCourse(_ course: SavedCourse) {
        var updated = [course] + savedCourses.filter { $0.name.lowercased() != course.name.lowercased() }
        if updated.count > 50 { updated = Array(updated.prefix(50)) }
        savedCourses = updated
    }

    // MARK: - Persistence

    private func persistRounds() {
        if let data = try? JSONEncoder().encode(rounds), let json = String(data: data, encoding: .utf8) {
            defaults.set(json, forKey: GolfStore.roundsKey)
        }
    }

    private func persistCourses() {
        if let data = try? JSONEncoder().encode(savedCourses), let json = String(data: data, encoding: .utf8) {
            defaults.set(json, forKey: GolfStore.coursesKey)
        }
    }

    private static func loadRounds(from defaults: UserDefaults) -> [GolfRound] {
        guard let json = defaults.string(forKey: roundsKey),
              let data = json.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([GolfRound].self, from: data) else {
            return []
        }
        return decoded
    }

    private static func loadCourses(from defaults: UserDefaults) -> [SavedCourse] {
        guard let json = defaults.string(forKey: coursesKey),
              let data = json.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([SavedCourse].self, from: data) else {
            return []
        }
        return decoded
    }

    /// User courses first, then the 145 starter tee entries, de-duplicated case-insensitively.
    static func mergeCourses(userCourses: [SavedCourse]) -> [SavedCourse] {
        var seen = Set<String>()
        var result: [SavedCourse] = []
        for course in userCourses + STARTER_COURSES {
            let key = course.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if seen.insert(key).inserted {
                result.append(course)
            }
        }
        return result
    }
}
