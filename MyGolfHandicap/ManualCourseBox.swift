import SwiftUI
import UIKit

/// "Add course manually" box shown directly below the course picker (Android v1.0.7–v1.0.8).
/// Collapsed by default; tapping expands an inline bordered entry box with Course / tee name,
/// Course rating (50.0..85.0) and Slope rating (55..155). "Use & save course" validates the
/// inputs, hands the new SavedCourse to onCourseSaved, then clears and collapses the box.
struct ManualCourseBox: View {
    var compact: Bool = false
    var accentColor: Color = Theme.mastersGreen
    let onCourseSaved: (SavedCourse) -> Void

    @State private var expanded = false
    @State private var name = ""
    @State private var ratingText = ""
    @State private var slopeText = ""
    @State private var error = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    expanded.toggle()
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus")
                        .foregroundColor(accentColor)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Add course manually")
                            .font(compact ? .subheadline.weight(.bold) : .headline.weight(.bold))
                            .foregroundColor(accentColor)
                        if !compact {
                            Text("Can't find your course? Enter it here.")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(accentColor)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, compact ? 10 : 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(expanded ? "Collapse add course manually" : "Expand add course manually")

            if expanded {
                Divider().overlay(accentColor.opacity(0.25))
                VStack(alignment: .leading, spacing: 8) {
                    LabeledField(
                        label: "Course / tee name",
                        placeholder: "e.g. Oakmont CC (Blue)",
                        text: Binding(
                            get: { name },
                            set: { newValue in
                                name = newValue
                                if !error.isEmpty { error = "" }
                            }
                        ),
                        keyboard: .default
                    )
                    HStack(spacing: 8) {
                        LabeledField(
                            label: "Course rating",
                            placeholder: "e.g. 72.4",
                            text: Binding(
                                get: { ratingText },
                                set: { newValue in
                                    ratingText = String(newValue.filter { $0.isNumber || $0 == "." }.prefix(5))
                                    if !error.isEmpty { error = "" }
                                }
                            ),
                            keyboard: .decimalPad
                        )
                        LabeledField(
                            label: "Slope rating",
                            placeholder: "e.g. 132",
                            text: Binding(
                                get: { slopeText },
                                set: { newValue in
                                    slopeText = String(newValue.filter { $0.isNumber }.prefix(3))
                                    if !error.isEmpty { error = "" }
                                }
                            ),
                            keyboard: .numberPad
                        )
                    }
                    Button {
                        saveCourse()
                    } label: {
                        Text("Use & save course")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Theme.emerald))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 2)

                    if !error.isEmpty {
                        Text(error)
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                }
                .padding(14)
            }
        }
        .background(RoundedRectangle(cornerRadius: 10).fill(Color(.systemBackground)))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(accentColor.opacity(0.55), lineWidth: 1)
        )
    }

    private func saveCourse() {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let r = Double(ratingText.trimmingCharacters(in: .whitespaces))
        let sl = Int(slopeText.trimmingCharacters(in: .whitespaces))
        if cleanName.isEmpty {
            error = "Enter a course / tee name."
            return
        }
        if r == nil || !(50.0...85.0).contains(r!) {
            error = "Course rating must be between 50.0 and 85.0."
            return
        }
        if sl == nil || !(55...155).contains(sl!) {
            error = "Slope rating must be between 55 and 155."
            return
        }
        error = ""
        onCourseSaved(SavedCourse(name: cleanName, rating: r!, slope: sl!))
        name = ""
        ratingText = ""
        slopeText = ""
        expanded = false
    }
}

/// Small labelled text field used across the form (matches the Material OutlinedTextField look).
struct LabeledField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .decimalPad

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            TextField(placeholder, text: $text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .default ? .words : .never)
                .autocorrectionDisabled()
                .padding(.horizontal, 10)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Theme.emerald.opacity(0.45), lineWidth: 1)
                )
        }
    }
}
