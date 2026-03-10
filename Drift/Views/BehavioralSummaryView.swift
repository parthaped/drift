import SwiftUI

struct BehavioralSummaryView: View {
    let summary: BehavioralSummary
    @Binding var supplementary: SupplementarySignals
    let onBack: () -> Void
    let onContinue: () -> Void

    @StateObject private var vm = BehavioralSummaryViewModel()
    @State private var appeared = false
    @State private var expandedCategory: OffScreenCategory?

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            VStack(spacing: 0) {
                DriftHeaderView(onBack: onBack)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DriftTheme.Spacing.md) {
                        ProgressIndicatorView(currentStep: 2, totalSteps: 5)

                        headerSection
                        timeCompositionCard
                        textureCards
                        topAppsCard
                        offScreenHeader
                        bodySection
                        mindSection
                        nutritionSection
                        restSection
                        connectionSection
                        narrativeCard

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 24)
                }

                GlowButton(title: "See Alignment") { onContinue() }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
            }
        }
        .onAppear {
            vm.summary = summary
            withAnimation(.easeOut(duration: 0.8)) { appeared = true }
        }
    }

    // MARK: - Off-Screen Category Enum

    private enum OffScreenCategory: String, CaseIterable {
        case body, mind, nutrition, rest, connection
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            Text("Today's Shape")
                .font(DriftTheme.Typography.screenTitle)
                .tracking(-0.3)
                .foregroundStyle(DriftTheme.Text.primary)

            Text(vm.poem)
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(DriftTheme.Text.tertiary)
                .lineSpacing(4)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 32)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Time Composition

    private var timeCompositionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TIME COMPOSITION")
                .font(.system(size: 11, weight: .medium))
                .tracking(2)
                .foregroundStyle(DriftTheme.Text.tertiary)

            GeometryReader { geo in
                HStack(spacing: 2) {
                    ForEach(vm.timeComposition, id: \.label) { segment in
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(segment.gradient)
                            .frame(width: max(4, geo.size.width * segment.fraction))
                    }
                }
            }
            .frame(height: 6)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))

            HStack(spacing: 16) {
                ForEach(vm.timeComposition, id: \.label) { segment in
                    HStack(spacing: 6) {
                        Circle()
                            .fill(segment.gradient)
                            .frame(width: 5, height: 5)
                        Text(segment.label)
                            .font(DriftTheme.Typography.micro)
                            .foregroundStyle(DriftTheme.Text.tertiary)
                    }
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(summary.formattedScreenTime)
                    .font(DriftTheme.Typography.metricValue)
                    .foregroundStyle(DriftTheme.Text.primary)
                Text("total screen time")
                    .font(DriftTheme.Typography.caption)
                    .foregroundStyle(DriftTheme.Text.tertiary)
            }
            .padding(.top, 4)
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }

    // MARK: - Texture Cards

    private var textureCards: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            MetricCardView(
                value: "\(summary.focusSessions)",
                label: "focus sessions",
                sublabel: summary.focusSessions > 0 ? "longest: \(summary.longestFocusBlock)m" : "no deep focus"
            )
            MetricCardView(
                value: "\(summary.pickupCount)",
                label: "pickups",
                sublabel: "first: \(summary.firstPickupTime)"
            )
            MetricCardView(
                value: summary.lateNightMinutes > 0 ? formatMinutes(summary.lateNightMinutes) : "none",
                label: "late-night",
                sublabel: summary.lateNightMinutes > 0 ? "last: \(summary.lastActivityTime)" : "clean wind-down"
            )
            MetricCardView(
                value: summary.bedtime.isEmpty ? "—" : summary.bedtime,
                label: "wind-down",
                sublabel: summary.wakeTime.isEmpty ? nil : "wake: \(summary.wakeTime)"
            )
        }
    }

    // MARK: - Top Apps

    private var topAppsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TOP APPS")
                .font(.system(size: 11, weight: .medium))
                .tracking(2)
                .foregroundStyle(DriftTheme.Text.tertiary)

            ForEach(vm.topApps) { app in
                appRow(app)
            }
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }

    private func appRow(_ app: AppUsageRecord) -> some View {
        HStack(spacing: 12) {
            Text(app.displayName)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(DriftTheme.Text.secondary)
                .frame(width: 72, alignment: .leading)

            GeometryReader { geo in
                let fraction = CGFloat(app.minutes) / CGFloat(max(1, summary.totalScreenMinutes))
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(gradientForCategory(app.category))
                    .frame(width: max(4, geo.size.width * fraction * 2.5))
            }
            .frame(height: 4)

            Text(formatMinutes(app.minutes))
                .font(DriftTheme.Typography.micro)
                .foregroundStyle(DriftTheme.Text.tertiary)
                .monospacedDigit()
        }
    }

    private func gradientForCategory(_ cat: AppCategory) -> LinearGradient {
        switch cat {
        case .socialMedia:   return DriftTheme.Category.socialMedia
        case .entertainment: return DriftTheme.Category.entertainment
        case .productivity:  return DriftTheme.Category.productivity
        case .messaging:     return DriftTheme.Category.messaging
        case .browsing:      return DriftTheme.Category.browsing
        case .other:         return DriftTheme.Category.browsing
        }
    }

    // MARK: - Off-Screen Header

    private var offScreenHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: "hand.raised.fingers.spread")
                    .font(.system(size: 16, weight: .light))
                    .foregroundStyle(DriftTheme.Accent.cyan)
                Text("Beyond the Screen")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(DriftTheme.Text.primary)
            }

            Text("Log what your phone can't measure. These signals shape your alignment score alongside screen time.")
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(DriftTheme.Text.tertiary)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    // MARK: - Body & Movement

    private var bodySection: some View {
        signalSection(icon: "figure.run", title: "BODY & MOVEMENT", accent: Color(hex: "5fcdff")) {
            toggleRow(icon: "figure.run", label: "Workout", isOn: $supplementary.workedOut)
            if supplementary.workedOut {
                minuteStepper(label: "Duration", value: $supplementary.workoutMinutes, range: 10...180, step: 10)
            }

            toggleRow(icon: "figure.flexibility", label: "Stretched / Yoga", isOn: $supplementary.stretchedOrYoga)

            toggleRow(icon: "sun.max", label: "Time outdoors", isOn: Binding(
                get: { supplementary.outdoorMinutes > 0 },
                set: { supplementary.outdoorMinutes = $0 ? 30 : 0 }
            ))
            if supplementary.outdoorMinutes > 0 {
                minuteStepper(label: "Duration", value: $supplementary.outdoorMinutes, range: 10...240, step: 15)
            }

            segmentedRow(
                icon: "shoeprints.fill",
                label: "Steps",
                selection: $supplementary.stepsEstimate,
                options: SupplementarySignals.StepRange.allCases
            )
        }
    }

    // MARK: - Mind & Focus

    private var mindSection: some View {
        signalSection(icon: "brain.head.profile", title: "MIND & FOCUS", accent: Color(hex: "8b7fff")) {
            toggleRow(icon: "brain.head.profile", label: "Meditation", isOn: $supplementary.meditated)
            if supplementary.meditated {
                minuteStepper(label: "Duration", value: $supplementary.meditationMinutes, range: 5...60, step: 5)
            }

            toggleRow(icon: "book.closed", label: "Read a book", isOn: $supplementary.readPhysicalBook)
            if supplementary.readPhysicalBook {
                minuteStepper(label: "Duration", value: $supplementary.readingMinutes, range: 10...180, step: 10)
            }

            toggleRow(icon: "pencil.line", label: "Journaled", isOn: $supplementary.journaled)

            toggleRow(icon: "rectangle.stack.badge.play", label: "Deep work blocks", isOn: Binding(
                get: { supplementary.deepWorkBlocks > 0 },
                set: { supplementary.deepWorkBlocks = $0 ? 1 : 0 }
            ))
            if supplementary.deepWorkBlocks > 0 {
                countStepper(label: "Blocks", value: $supplementary.deepWorkBlocks, range: 1...8)
            }

            toggleRow(icon: "lightbulb", label: "Learned something new", isOn: $supplementary.learnedSomethingNew)
        }
    }

    // MARK: - Nutrition & Hydration

    private var nutritionSection: some View {
        signalSection(icon: "fork.knife", title: "NUTRITION & HYDRATION", accent: Color(hex: "4a9eff")) {
            segmentedRow(
                icon: "leaf.circle",
                label: "Meals",
                selection: $supplementary.mealQuality,
                options: SupplementarySignals.MealQuality.allCases
            )

            segmentedRow(
                icon: "drop",
                label: "Water",
                selection: $supplementary.waterIntake,
                options: SupplementarySignals.HydrationLevel.allCases
            )

            toggleRow(icon: "xmark.circle", label: "Avoided junk food", isOn: $supplementary.avoidedJunkFood)
            toggleRow(icon: "frying.pan", label: "Cooked at home", isOn: $supplementary.cookedAtHome)
            toggleRow(icon: "cup.and.saucer", label: "Late caffeine (after 2pm)", isOn: $supplementary.caffeineLate)
        }
    }

    // MARK: - Rest & Recovery

    private var restSection: some View {
        signalSection(icon: "moon.zzz", title: "REST & RECOVERY", accent: Color(hex: "cf6bff")) {
            segmentedRow(
                icon: "bed.double",
                label: "Sleep",
                selection: $supplementary.sleepQuality,
                options: SupplementarySignals.SleepQuality.allCases
            )

            toggleRow(icon: "pause.circle", label: "Took screen breaks", isOn: $supplementary.tookBreaks)
            toggleRow(icon: "powersleep", label: "Napped", isOn: $supplementary.napped)
        }
    }

    // MARK: - Connection

    private var connectionSection: some View {
        signalSection(icon: "person.2", title: "CONNECTION", accent: Color(hex: "ff6b9d")) {
            toggleRow(icon: "person.2", label: "Quality social time (IRL)", isOn: $supplementary.socialTimeIRL)
            toggleRow(icon: "phone.arrow.up.right", label: "Called / FaceTimed someone", isOn: $supplementary.calledSomeone)
            toggleRow(icon: "heart.circle", label: "Act of kindness", isOn: $supplementary.actOfKindness)
        }
    }

    // MARK: - Signal Section Container

    private func signalSection<Content: View>(icon: String, title: String, accent: Color, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(accent)
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .tracking(2)
                    .foregroundStyle(DriftTheme.Text.tertiary)
            }

            VStack(spacing: 8) {
                content()
            }
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }

    // MARK: - Toggle Row

    private func toggleRow(icon: String, label: String, isOn: Binding<Bool>) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                isOn.wrappedValue.toggle()
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(isOn.wrappedValue ? DriftTheme.Accent.cyan : DriftTheme.Text.tertiary)
                    .frame(width: 24)

                Text(label)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(isOn.wrappedValue ? DriftTheme.Text.primary : DriftTheme.Text.secondary)

                Spacer()

                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isOn.wrappedValue
                            ? DriftTheme.Accent.blue.opacity(0.2)
                            : DriftTheme.Background.surface)
                        .frame(width: 44, height: 26)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(isOn.wrappedValue
                                    ? DriftTheme.Aligned.border
                                    : DriftTheme.Neutral.border, lineWidth: 1)
                        )

                    Circle()
                        .fill(isOn.wrappedValue ? DriftTheme.Accent.blue : DriftTheme.Text.tertiary)
                        .frame(width: 18, height: 18)
                        .offset(x: isOn.wrappedValue ? 9 : -9)
                        .animation(.easeInOut(duration: 0.2), value: isOn.wrappedValue)
                }
            }
            .padding(.vertical, 3)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Segmented Picker Row

    private func segmentedRow<T: RawRepresentable & Hashable>(
        icon: String, label: String, selection: Binding<T>, options: [T]
    ) -> some View where T.RawValue == String {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(DriftTheme.Text.tertiary)
                    .frame(width: 24)

                Text(label)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(DriftTheme.Text.secondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(options, id: \.self) { option in
                        let isSelected = selection.wrappedValue == option
                        Button {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                selection.wrappedValue = option
                            }
                        } label: {
                            Text(option.rawValue)
                                .font(.system(size: 11, weight: isSelected ? .medium : .regular))
                                .foregroundStyle(isSelected ? DriftTheme.Text.primary : DriftTheme.Text.tertiary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(isSelected
                                            ? DriftTheme.Accent.blue.opacity(0.15)
                                            : DriftTheme.Background.surface)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(isSelected
                                            ? DriftTheme.Aligned.border
                                            : DriftTheme.Neutral.border, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.leading, 36)
            }
        }
        .padding(.vertical, 2)
    }

    // MARK: - Minute Stepper

    private func minuteStepper(label: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int) -> some View {
        HStack(spacing: 12) {
            Spacer().frame(width: 36)
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(DriftTheme.Text.tertiary)

            Spacer()

            HStack(spacing: 12) {
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        value.wrappedValue = max(range.lowerBound, value.wrappedValue - step)
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(DriftTheme.Text.secondary)
                        .frame(width: 28, height: 28)
                        .background(DriftTheme.Background.surface)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text("\(value.wrappedValue)m")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(DriftTheme.Accent.cyan)
                    .monospacedDigit()
                    .frame(width: 44)

                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        value.wrappedValue = min(range.upperBound, value.wrappedValue + step)
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(DriftTheme.Text.secondary)
                        .frame(width: 28, height: 28)
                        .background(DriftTheme.Background.surface)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.leading, 4)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    // MARK: - Count Stepper

    private func countStepper(label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack(spacing: 12) {
            Spacer().frame(width: 36)
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(DriftTheme.Text.tertiary)

            Spacer()

            HStack(spacing: 12) {
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        value.wrappedValue = max(range.lowerBound, value.wrappedValue - 1)
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(DriftTheme.Text.secondary)
                        .frame(width: 28, height: 28)
                        .background(DriftTheme.Background.surface)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text("\(value.wrappedValue)")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(DriftTheme.Accent.cyan)
                    .monospacedDigit()
                    .frame(width: 44)

                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        value.wrappedValue = min(range.upperBound, value.wrappedValue + 1)
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(DriftTheme.Text.secondary)
                        .frame(width: 28, height: 28)
                        .background(DriftTheme.Background.surface)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.leading, 4)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    // MARK: - Narrative

    private var narrativeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("THE DAY'S SHAPE")
                .font(.system(size: 11, weight: .medium))
                .tracking(2)
                .foregroundStyle(DriftTheme.Text.tertiary)

            Text(vm.narrative)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(DriftTheme.Text.secondary)
                .lineSpacing(5)
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }
}
