import SwiftUI

/// Inline Course Handicap banner shown directly under the single course picker
/// (+ Add course manually box) inside the Add Round flow (Android v1.0.8 parity).
/// WHS formula: Course Handicap = round(Handicap Index × (Slope Rating ÷ 113) + (Course Rating − Par)).
/// A plus (negative) result is shown in standard golf notation, e.g. "+2 strokes".
struct CourseHandicapBanner: View {
    let handicapIndex: Double?
    let course: String
    let rating: String
    let slope: String
    let par: String
    let onParChange: (String) -> Void

    private var ratingValue: Double? {
        Double(rating.trimmingCharacters(in: .whitespaces))
    }

    private var slopeValue: Int? {
        Int(slope.trimmingCharacters(in: .whitespaces))
    }

    private var parValue: Int? {
        Int(par.trimmingCharacters(in: .whitespaces))
    }

    private var parValid: Bool {
        guard let p = parValue else { return false }
        return (54...78).contains(p)
    }

    private var courseHandicap: Int? {
        guard let hi = handicapIndex, let r = ratingValue, let s = slopeValue, let p = parValue, (54...78).contains(p) else {
            return nil
        }
        return Int(floor(hi * (Double(s) / 113.0) + (r - Double(p)) + 0.5))
    }

    private var strokesLabel: String? {
        guard let ch = courseHandicap else { return nil }
        if ch < 0 { return "+\(-ch)" }
        return "\(ch)"
    }

    private var strokesUnit: String {
        (courseHandicap == -1 || courseHandicap == 1) ? "stroke" : "strokes"
    }

    var body: some View {
        if handicapIndex == nil {
            Text("Add 3 rounds to see your Course Handicap")
                .font(.footnote)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 4)
                .padding(.top, 2)
        } else if course.trimmingCharacters(in: .whitespaces).isEmpty || ratingValue == nil || slopeValue == nil {
            Text("Select a course / tee to see your Course Handicap")
                .font(.footnote)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 4)
                .padding(.top, 2)
        } else {
            bannerContent
        }
    }

    private var bannerContent: some View {
        let trimmedRating = rating.trimmingCharacters(in: .whitespaces)
        let trimmedPar = par.trimmingCharacters(in: .whitespaces)
        let indexText = String(format: "%.1f", handicapIndex ?? 0.0)
        return HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                if let label = strokesLabel {
                    Text("Course Handicap: \(label) \(strokesUnit)")
                        .font(.headline.weight(.bold))
                        .foregroundColor(Theme.mastersGreen)
                } else {
                    Text("Par must be between 54 and 78.")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.red)
                }
                Text("Index \(indexText) · Slope \(slopeValue ?? 0) · Rating \(trimmedRating) · Par \(trimmedPar.isEmpty ? "—" : trimmedPar)")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 2) {
                Text("Par")
                    .font(.caption2)
                    .foregroundColor(parValid ? Theme.emerald : Color.red)
                TextField("72", text: Binding(
                    get: { par },
                    set: { newValue in
                        onParChange(String(newValue.filter { $0.isNumber }.prefix(2)))
                    }
                ))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .frame(width: 56)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(parValid ? Theme.emerald : Color.red, lineWidth: 1)
                )
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Theme.paleGreen))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Theme.mastersGreen.opacity(0.35), lineWidth: 1)
        )
    }
}
