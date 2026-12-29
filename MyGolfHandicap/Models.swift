import Foundation

/// One 18-hole round. Dates are stored canonically as YYYY-MM-DD.
struct GolfRound: Codable, Identifiable, Equatable {
      let id: UUID
      let date: String
      let course: String
      let score: Int
      let rating: Double
      let slope: Int
      let pcc: Double

      init(id: UUID = UUID(), date: String, course: String, score: Int, rating: Double, slope: Int, pcc: Double) {
                self.id = id
                self.date = date
                self.course = course
                self.score = score
                self.rating = rating
                self.slope = slope
                self.pcc = pcc
      }

      private enum CodingKeys: String, CodingKey {
                case id, date, course, score, rating, slope, pcc
      }

      /// Decodes the Android-shaped JSON (no `id`) as well as our own saved JSON.
      init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
                date = try container.decode(String.self, forKey: .date)
                course = try container.decode(String.self, forKey: .course)
                score = try container.decode(Int.self, forKey: .score)
                rating = try container.decode(Double.self, forKey: .rating)
                slope = try container.decode(Int.self, forKey: .slope)
                pcc = try container.decode(Double.self, forKey: .pcc)
      }

      /// Score Differential = floor(((score − rating − pcc) × 113 ÷ slope) × 10 + 0.5) ÷ 10
      /// (identical to the Android v1.0.8 implementation).
      var differential: Double {
                floor(((Double(score) - rating - pcc) * 113.0 / Double(slope)) * 10.0 + 0.5) / 10.0
      }
}

struct HandicapResult: Equatable {
      let index: Double?
      let used: Int
      let adjustment: Double
      let message: String
}

enum HandicapCalculator {
      /// WHS Rule 5.2a for 18-hole Score Differentials. Rounds are ordered newest first.
      /// Mirrors the Android v1.0.8 HandicapCalculator.
      static func calculate(rounds: [GolfRound]) -> HandicapResult {
                let count = min(rounds.count, 20)
                if count < 3 {
                              return HandicapResult(index: nil, used: 0, adjustment: 0.0, message: "Add at least 3 eligible 18-hole rounds.")
                }
                let used: Int
                let adjustment: Double
                switch count {
                          case 3:
                              used = 1; adjustment = -2.0
                          case 4:
                              used = 1; adjustment = -1.0
                          case 5:
                              used = 1; adjustment = 0.0
                          case 6:
                              used = 2; adjustment = -1.0
                          case 7, 8:
                              used = 2; adjustment = 0.0
                          case 9...11:
                              used = 3; adjustment = 0.0
                          case 12...14:
                              used = 4; adjustment = 0.0
                          case 15, 16:
                              used = 5; adjustment = 0.0
                          case 17, 18:
                              used = 6; adjustment = 0.0
                          case 19:
                              used = 7; adjustment = 0.0
                          default:
                              used = 8; adjustment = 0.0
                }
                let selected = rounds.prefix(count).map { $0.differential }.sorted().prefix(used)
                let average = selected.reduce(0.0, +) / Double(used)
                let raw = average + adjustment
                let index = min((raw * 10.0).rounded() / 10.0, 54.0)
                return HandicapResult(
                              index: index,
                              used: used,
                              adjustment: adjustment,
                              message: "Based on \(used) lowest of the most recent \(count) rounds."
                )
      }
}
