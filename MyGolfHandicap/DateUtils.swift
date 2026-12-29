import Foundation

/// Date input format is MMDDYYYY (8 digits, numeric keyboard). New rounds are stored as
/// canonical YYYY-MM-DD; rounds saved by older versions (YYYY-MM-DD, MM/DD/YYYY, 6-digit
/// MMDDYY, "No date", or free text) still display without crashing.
enum DateUtils {

    static func isLeapYear(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    }

    static func daysInMonth(_ month: Int, _ year: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: return 31
        case 4, 6, 9, 11: return 30
        case 2: return isLeapYear(year) ? 29 : 28
        default: return 0
        }
    }

    private static func matches(_ pattern: String, _ value: String) -> Bool {
        value.range(of: pattern, options: .regularExpression) != nil
    }

    /// Validates an MMDDYYYY input string. Returns a friendly error message, or nil when valid.
    static func validateDateInput(_ input: String) -> String? {
        let v = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if v.isEmpty { return "Enter the date as MMDDYYYY (e.g. 12282026)." }
        if !matches("^\\d{8}$", v) { return "Date must be 8 digits in MMDDYYYY format (e.g. 12282026)." }
        let month = Int(v.prefix(2)) ?? 0
        let day = Int(v.dropFirst(2).prefix(2)) ?? 0
        let year = Int(v.dropFirst(4).prefix(4)) ?? 0
        if !(1...12).contains(month) { return "Month must be 01–12 in MMDDYYYY format (e.g. 12282026)." }
        if !(1900...2100).contains(year) { return "Year must be a 4-digit year between 1900 and 2100." }
        let dayText = String(v.dropFirst(2).prefix(2))
        if !(1...31).contains(day) || day > daysInMonth(month, year) {
            return "Day \(dayText) is not valid for month \(String(v.prefix(2)))."
        }
        return nil
    }

    /// Converts a validated 8-digit MMDDYYYY string to the stored YYYY-MM-DD format.
    static func dateInputToIso(_ input: String) -> String {
        let v = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let mm = String(v.prefix(2))
        let dd = String(v.dropFirst(2).prefix(2))
        let yyyy = String(v.dropFirst(4).prefix(4))
        return "\(yyyy)-\(mm)-\(dd)"
    }

    /// Formats a saved round date as MM/DD/YYYY; unrecognized legacy text is returned as-is.
    static func formatDisplayDate(_ saved: String) -> String {
        let v = saved.trimmingCharacters(in: .whitespacesAndNewlines)
        if v.isEmpty { return v }
        if matches("^\\d{8}$", v) {
            return "\(v.prefix(2))/\(v.dropFirst(2).prefix(2))/\(v.dropFirst(4).prefix(4))"
        }
        // ISO: YYYY-MM-DD (also accepts . or / separators)
        if let parts = capture("^(\\d{4})[-/.](\\d{1,2})[-/.](\\d{1,2})$", v), parts.count == 3 {
            let y = parts[0], m = pad2(parts[1]), d = pad2(parts[2])
            return "\(m)/\(d)/\(y)"
        }
        // Slash: M/D/YYYY
        if let parts = capture("^(\\d{1,2})[-/.](\\d{1,2})[-/.](\\d{4})$", v), parts.count == 3 {
            return "\(pad2(parts[0]))/\(pad2(parts[1]))/\(parts[2])"
        }
        // Six digits: MMDDYY
        if let parts = capture("^(\\d{2})(\\d{2})(\\d{2})$", v), parts.count == 3 {
            let m = Int(parts[0]) ?? 0
            let d = Int(parts[1]) ?? 0
            if (1...12).contains(m) && (1...31).contains(d) {
                return "\(parts[0])/\(parts[1])/20\(parts[2])"
            }
        }
        return v
    }

    private static func pad2(_ s: String) -> String {
        s.count >= 2 ? s : "0" + s
    }

    private static func capture(_ pattern: String, _ value: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(value.startIndex..<value.endIndex, in: value)
        guard let match = regex.firstMatch(in: value, options: [], range: range), match.numberOfRanges > 1 else { return nil }
        var groups: [String] = []
        for i in 1..<match.numberOfRanges {
            if let r = Range(match.range(at: i), in: value) {
                groups.append(String(value[r]))
            } else {
                groups.append("")
            }
        }
        return groups
    }

    // MARK: - iOS calendar picker helpers

    private static func formatter(_ format: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = Calendar(identifier: .gregorian)
        f.dateFormat = format
        return f
    }

    static func mmddYYYY(from date: Date) -> String {
        formatter("MMddyyyy").string(from: date)
    }

    /// Parses a valid MMDDYYYY string into a Date, or nil when invalid.
    static func date(fromInput input: String) -> Date? {
        guard validateDateInput(input) == nil else { return nil }
        return formatter("MMddyyyy").date(from: input.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
