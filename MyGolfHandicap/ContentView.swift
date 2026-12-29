import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: GolfStore
    @EnvironmentObject private var ads: AdsManager

    @State private var date = ""
    @State private var course = ""
    @State private var score = ""
    @State private var rating = ""
    @State private var slope = "113"
    @State private var pcc = "0"
    @State private var par = "72"
    @State private var error = ""
    @State private var courseMenuExpanded = false
    @State private var suppressCourseAutoOpen = false
    @State private var showDatePicker = false
    @State private var pickedDate = Date()

    private var result: HandicapResult {
        HandicapCalculator.calculate(rounds: store.rounds)
    }

    private var filteredCourses: [SavedCourse] {
        let q = course.trimmingCharacters(in: .whitespacesAndNewlines)
        if q.isEmpty { return store.savedCourses }
        if store.savedCourses.contains(where: { $0.name.caseInsensitiveCompare(q) == .orderedSame }) {
            return store.savedCourses
        }
        let tokens = q.split(whereSeparator: { $0.isWhitespace }).map(String.init).filter { !$0.isEmpty }
        return store.savedCourses.filter { c in
            tokens.allSatisfy { token in
                c.name.range(of: token, options: .caseInsensitive) != nil
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        indexCard
                        Text("Add an 18-hole round")
                            .font(.title3.weight(.bold))
                        dateField
                        VStack(alignment: .leading, spacing: 8) {
                            coursePicker
                            ManualCourseBox(accentColor: Theme.mastersGreen) { saved in
                                store.upsertCourse(saved)
                                suppressCourseAutoOpen = true
                                course = saved.name
                                rating = Self.ratingText(saved.rating)
                                slope = "\(saved.slope)"
                                courseMenuExpanded = false
                            }
                            CourseHandicapBanner(
                                handicapIndex: result.index,
                                course: course,
                                rating: rating,
                                slope: slope,
                                par: par,
                                onParChange: { par = $0 }
                            )
                        }
                        HStack(spacing: 8) {
                            LabeledField(label: "Gross score", placeholder: "e.g. 86", text: $score, keyboard: .numberPad)
                            LabeledField(label: "Course rating", placeholder: "e.g. 72.4", text: $rating, keyboard: .decimalPad)
                        }
                        HStack(spacing: 8) {
                            LabeledField(label: "Slope rating", placeholder: "e.g. 132", text: $slope, keyboard: .numberPad)
                            LabeledField(label: "PCC adjustment", placeholder: "0", text: $pcc, keyboard: .decimalPad)
                        }
                        Button {
                            addRound()
                        } label: {
                            Text("Add round")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Theme.emerald))
                        }
                        .buttonStyle(.plain)
                        if !error.isEmpty {
                            Text(error)
                                .font(.footnote)
                                .foregroundColor(.red)
                        }
                        Text("Recent rounds")
                            .font(.title3.weight(.bold))
                        if store.rounds.isEmpty {
                            Text("Your saved rounds will appear here.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(Array(store.rounds.enumerated()), id: \.offset) { index, round in
                                roundCard(round, index: index)
                            }
                        }
                        notesSection
                    }
                    .padding(16)
                }
                .navigationTitle("My Golf Handicap")
                .navigationBarTitleDisplayMode(.large)
            }
            if ads.isReady {
                BannerAdContainer(adUnitID: AdsManager.bannerUnitID)
            }
        }
        .onAppear {
            ads.start()
        }
        .sheet(isPresented: $showDatePicker) {
            datePickerSheet
        }
    }

    // MARK: - Index card (Masters emerald & gold)

    private var indexCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("ESTIMATED HANDICAP INDEX")
                .font(.caption.weight(.bold))
                .kerning(1.4)
                .foregroundColor(Theme.gold)
            Text(result.index.map { String(format: "%.1f", $0) } ?? "—")
                .font(.system(size: 56, weight: .bold))
                .foregroundColor(.white)
            Text(result.message)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.92))
            Text("\(store.rounds.count) rounds saved")
                .font(.footnote)
                .foregroundColor(Theme.gold)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 12).fill(Theme.mastersGreen))
    }

    // MARK: - Date

    private var dateField: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Date (MMDDYYYY)")
                .font(.caption)
                .foregroundColor(.secondary)
            HStack(spacing: 8) {
                TextField("e.g. 12282026", text: $date)
                    .keyboardType(.numberPad)
                    .onChange(of: date) { newValue in
                        let filtered = String(newValue.filter { $0.isNumber }.prefix(8))
                        if filtered != newValue { date = filtered }
                    }
                Button {
                    pickedDate = DateUtils.date(fromInput: date) ?? Date()
                    showDatePicker = true
                } label: {
                    Image(systemName: "calendar")
                        .font(.title3)
                        .foregroundColor(Theme.emerald)
                }
                .accessibilityLabel("Pick date from calendar")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Theme.emerald.opacity(0.45), lineWidth: 1)
            )
        }
    }

    private var datePickerSheet: some View {
        NavigationStack {
            VStack(spacing: 12) {
                DatePicker("Round date", selection: $pickedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding(.horizontal, 8)
                Button {
                    date = DateUtils.mmddYYYY(from: pickedDate)
                    showDatePicker = false
                } label: {
                    Text("Use this date")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.emerald))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                Spacer()
            }
            .padding(.top, 8)
            .navigationTitle("Pick a date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showDatePicker = false }
                }
            }
        }
    }

    // MARK: - Course picker (single merged list, multi-word search)

    private var coursePicker: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Course / tee name")
                .font(.caption)
                .foregroundColor(.secondary)
            HStack(spacing: 8) {
                TextField("Search or pick a course / tee", text: $course)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .onChange(of: course) { _ in
                        if suppressCourseAutoOpen {
                            suppressCourseAutoOpen = false
                        } else {
                            courseMenuExpanded = true
                        }
                    }
                Button {
                    courseMenuExpanded.toggle()
                } label: {
                    Image(systemName: courseMenuExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(Theme.emerald)
                }
                .accessibilityLabel(courseMenuExpanded ? "Hide course list" : "Show course list")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Theme.emerald.opacity(0.45), lineWidth: 1)
            )

            if courseMenuExpanded && !filteredCourses.isEmpty {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(filteredCourses) { preset in
                            Button {
                                suppressCourseAutoOpen = true
                                course = preset.name
                                rating = Self.ratingText(preset.rating)
                                slope = "\(preset.slope)"
                                courseMenuExpanded = false
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(preset.name)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundColor(.primary)
                                    Text("Rating \(Self.ratingText(preset.rating)) / Slope \(preset.slope)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Divider().padding(.leading, 12)
                        }
                    }
                }
                .frame(maxHeight: 300)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color(.secondarySystemBackground)))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Theme.mastersGreen.opacity(0.25), lineWidth: 1)
                )
            }
        }
    }

    // MARK: - Rounds

    private func roundCard(_ round: GolfRound, index: Int) -> some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Text(round.course)
                    .font(.subheadline.weight(.semibold))
                Text("\(DateUtils.formatDisplayDate(round.date))  •  Score \(round.score)  •  Rating \(Self.ratingText(round.rating)) / Slope \(round.slope)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("Differential: \(String(format: "%.1f", round.differential))")
                    .font(.subheadline)
            }
            Spacer(minLength: 0)
            Button("Delete") {
                store.deleteRound(at: index)
            }
            .font(.subheadline)
            .foregroundColor(Theme.emerald)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Calculation notes")
                .font(.subheadline.weight(.bold))
            Text("Score Differential = (Adjusted Gross Score − Course Rating − PCC) × 113 ÷ Slope Rating. Differentials are rounded to one decimal. This basic calculator applies the WHS score-count table and 54.0 maximum.")
                .font(.caption)
                .foregroundColor(.secondary)
            Text("Not included: 9-hole score pairing, exceptional-score reduction, soft/hard caps, committee adjustments, or official score posting. My Golf Handicap is not affiliated with, endorsed by, or an official GHIN service. This is an estimate, not an official GHIN Handicap Index.")
                .font(.caption)
                .foregroundColor(.red)
        }
        .padding(.top, 4)
        .padding(.bottom, 12)
    }

    // MARK: - Actions

    private func addRound() {
        let dateError = DateUtils.validateDateInput(date)
        let s = Int(score.trimmingCharacters(in: .whitespaces))
        let r = Double(rating.trimmingCharacters(in: .whitespaces))
        let sl = Int(slope.trimmingCharacters(in: .whitespaces))
        let pc = Double(pcc.trimmingCharacters(in: .whitespaces))

        if let dateError {
            error = dateError
            return
        }
        if s == nil || !(50...180).contains(s!) {
            error = "Gross score must be between 50 and 180."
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
        if pc == nil || !(-1.0...3.0).contains(pc!) {
            error = "PCC adjustment must be between -1 and 3."
            return
        }
        error = ""

        let trimmedCourse = course.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanCourse = trimmedCourse.isEmpty ? "Course" : trimmedCourse
        let round = GolfRound(
            date: DateUtils.dateInputToIso(date),
            course: cleanCourse,
            score: s!,
            rating: r!,
            slope: sl!,
            pcc: pc!
        )
        store.addRound(round)
        if cleanCourse != "Course" {
            store.upsertCourse(SavedCourse(name: cleanCourse, rating: r!, slope: sl!))
        }
        date = ""
        suppressCourseAutoOpen = true
        course = ""
        score = ""
        rating = ""
        slope = "113"
        pcc = "0"
        courseMenuExpanded = false
    }

    /// Formats a rating the way the Android app displays it (e.g. 72.4, 69.0).
    private static func ratingText(_ value: Double) -> String {
        "\(value)"
    }
}

#Preview {
    ContentView()
        .environmentObject(GolfStore())
        .environmentObject(AdsManager())
}
