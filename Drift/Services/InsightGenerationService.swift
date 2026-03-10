import Foundation

/// Generates emotionally intelligent, behaviorally grounded insights from alignment results.
struct InsightGenerationService {

    func generate(
        result: AlignmentResult,
        summary: BehavioralSummary,
        traits: [FutureTrait],
        supplementary: SupplementarySignals = SupplementarySignals()
    ) -> GeneratedInsights {
        let sorted = result.breakdown
            .map { (signal: $0.key, net: $0.value.net) }
            .sorted { $0.net > $1.net }

        let strongest = sorted.first
        let weakest = sorted.last
        let strongestDim = strongest.flatMap { BehavioralDimension(rawValue: $0.signal) }
        let weakestDim = weakest.flatMap { BehavioralDimension(rawValue: $0.signal) }

        return GeneratedInsights(
            positiveDriver: buildPositiveDriver(strongestDim, summary: summary, traitScores: result.traitScores),
            driftFactor: buildDriftFactor(weakestDim, summary: summary, traitScores: result.traitScores),
            reflectiveInsight: buildReflectiveInsight(result.score, summary: summary, traitScores: result.traitScores),
            nextStep: buildNextStep(weakestDim, summary: summary),
            strongestSignal: strongestDim?.label ?? "behavioral pattern",
            weakestSignal: weakestDim?.label ?? "behavioral pattern",
            currentState: deriveCurrentState(result.score, weakest: weakestDim, summary: summary),
            futureState: deriveFutureState(traits),
            narrative: buildNarrative(summary),
            poem: buildPoem(summary)
        )
    }

    // MARK: - Positive Driver

    private func buildPositiveDriver(_ dim: BehavioralDimension?, summary: BehavioralSummary, traitScores: [TraitScore]) -> String {
        let topTrait = traitScores.first?.trait
        let traitNote = topTrait.map { ", reinforcing your vision of becoming \($0)" } ?? ""

        switch dim {
        case .productiveMinutes:
            let apps = summary.topApps(in: .productivity)
            if !apps.isEmpty {
                return "Your time in \(appNames(apps)) created a grounding rhythm\(traitNote)."
            }
            return "Productive focus was your strongest alignment signal today\(traitNote)."
        case .focusSessions:
            return "\(summary.focusSessions) uninterrupted focus sessions gave your day structure and continuity\(traitNote)."
        case .longestFocusBlock:
            return "A \(summary.longestFocusBlock)-minute sustained focus block was the deepest signal of alignment today\(traitNote)."
        case .calendarAdherence:
            return "Following your planned schedule kept you converging toward intention\(traitNote)."
        default:
            return "\(dim?.label.capitalized ?? "Behavioral continuity") was your most aligned signal today\(traitNote)."
        }
    }

    // MARK: - Drift Factor

    private func buildDriftFactor(_ dim: BehavioralDimension?, summary: BehavioralSummary, traitScores: [TraitScore]) -> String {
        let weakTrait = traitScores.last?.trait
        let traitNote = weakTrait.map { " This pattern works against becoming \($0)." } ?? ""

        switch dim {
        case .socialMediaMinutes:
            let apps = summary.topApps(in: .socialMedia)
            let mins = apps.reduce(0) { $0 + $1.minutes }
            if !apps.isEmpty && mins > 30 {
                return "\(appNames(apps)) consumed \(mins) minutes of reactive scrolling, fragmenting your attention.\(traitNote)"
            }
            return "Social media introduced drift through passive consumption.\(traitNote)"
        case .lateNightMinutes:
            return "\(summary.lateNightMinutes) minutes of screen use past midnight (last activity: \(summary.lastActivityTime)) disrupted your wind-down window.\(traitNote)"
        case .pickupCount:
            return "\(summary.pickupCount) phone pickups created a compulsive interrupt pattern throughout your day.\(traitNote)"
        case .appSwitchCount:
            return "\(summary.appSwitchCount) app switches fragmented your attention into shallow, reactive bursts.\(traitNote)"
        case .entertainmentMinutes:
            let apps = summary.topApps(in: .entertainment)
            if !apps.isEmpty {
                return "\(appNames(apps)) pulled you into passive consumption, displacing intentional time.\(traitNote)"
            }
            return "Passive entertainment widened the gap between behavior and intention.\(traitNote)"
        case .workHourDistractions:
            return "\(summary.workHourDistractions) distracting switches during work hours eroded your focus rhythm.\(traitNote)"
        case .totalScreenMinutes:
            return "\(formatMinutes(summary.totalScreenMinutes)) of total screen time saturated your day, leaving little room for presence.\(traitNote)"
        default:
            return "\(dim?.label.capitalized ?? "Fragmentation") introduced drift into your behavioral pattern.\(traitNote)"
        }
    }

    // MARK: - Reflective Insight

    private func buildReflectiveInsight(_ score: Int, summary: BehavioralSummary, traitScores: [TraitScore]) -> String {
        let topTrait = traitScores.first?.trait

        if score >= 70 {
            if let t = topTrait {
                return "Your digital patterns reflect genuine movement toward becoming \(t). The coherence between your choices and your identity is visible."
            }
            return "Sustained focus and low fragmentation — your behavior is aligned with your identity."
        }
        if score >= 40 {
            if let t = topTrait {
                return "Parts of your day moved toward \(t), but others pulled you into fragmented, reactive patterns. Both are real."
            }
            return "The tension between focused blocks and scattered usage created an unsteady rhythm. That's information, not judgment."
        }
        if let t = topTrait {
            return "The distance between today's patterns and becoming \(t) is wider than usual. Gentle recalibration starts with noticing."
        }
        return "Today's signals show a day shaped more by reaction than intention. That's okay — drift is information, not failure."
    }

    // MARK: - Next Step

    private func buildNextStep(_ dim: BehavioralDimension?, summary: BehavioralSummary) -> String {
        switch dim {
        case .socialMediaMinutes:
            let top = summary.topApps(in: .socialMedia).first
            if let app = top { return "Tomorrow, delay opening \(app.displayName) until after your first focus block." }
            return "Protect your first 60 minutes tomorrow from social apps."
        case .lateNightMinutes:   return "Set a digital wind-down for 10:30 PM tonight. Let your screen go dark before you do."
        case .pickupCount:        return "Try one 90-minute stretch tomorrow with your phone in another room."
        case .appSwitchCount:     return "Batch your checking — designate two windows for messages and social instead of constant switching."
        case .entertainmentMinutes:
            let top = summary.topApps(in: .entertainment).first
            if let app = top { return "Replace 30 minutes of \(app.displayName) with one intentional creative or productive session." }
            return "Replace 30 minutes of passive watching with one intentional task."
        case .workHourDistractions: return "Enable Focus Mode during your next deep work block to protect against work-hour drift."
        case .totalScreenMinutes:   return "Introduce one screen-free hour during your most mentally sharp time."
        case .focusSessions:        return "Schedule one 25-minute distraction-free block first thing tomorrow."
        case .longestFocusBlock:    return "Build toward a 45-minute uninterrupted session — start with 20 and add 5 each day."
        default:                    return "Choose one small boundary to protect your attention tomorrow."
        }
    }

    // MARK: - State Derivation

    private func deriveCurrentState(_ score: Int, weakest: BehavioralDimension?, summary: BehavioralSummary) -> String {
        if score >= 70 { return "mostly grounded, minor drift" }
        switch weakest {
        case .socialMediaMinutes:
            let top = summary.topApps(in: .socialMedia).first
            return top.map { "reactive, pulled by \($0.displayName)" } ?? "reactive, scroll-driven"
        case .entertainmentMinutes:  return "passive, consumption-heavy"
        case .lateNightMinutes:      return "restless, late-night patterns"
        case .pickupCount:           return "compulsive, interrupt-driven"
        case .appSwitchCount:        return "fragmented, scattered"
        case .totalScreenMinutes:    return "screen-saturated, low presence"
        case .workHourDistractions:  return "distracted during peak hours"
        case .focusSessions:         return "shallow, unfocused patterns"
        case .longestFocusBlock:     return "unable to sustain depth"
        default:                     return "unsteady, navigating drift"
        }
    }

    private func deriveFutureState(_ traits: [FutureTrait]) -> String {
        if traits.isEmpty { return "aligned, converging" }
        return traits.prefix(2).map { $0.rawValue.lowercased() }.joined(separator: ", ")
    }

    // MARK: - Narrative & Poem

    private func buildNarrative(_ s: BehavioralSummary) -> String {
        var n = "Your screen was active for \(s.formattedScreenTime) today. "

        let prodApps = s.topApps(in: .productivity)
        let socialApps = s.topApps(in: .socialMedia)

        if s.productiveMinutes > s.socialMediaMinutes + s.entertainmentMinutes {
            n += "Most of that time was spent in productive flow"
            if !prodApps.isEmpty { n += " — \(appNames(prodApps)) anchored your day" }
            n += ". "
        } else if s.socialMediaMinutes > s.productiveMinutes {
            n += "Social media outpaced productive time"
            if !socialApps.isEmpty { n += " — \(appNames(socialApps)) drew the most attention" }
            n += ". "
        } else {
            n += "Your time was split across categories with no dominant pattern. "
        }

        if s.focusSessions > 0 {
            n += "You entered deep focus \(s.focusSessions) time\(s.focusSessions > 1 ? "s" : ""), with your longest unbroken stretch lasting \(s.longestFocusBlock) minutes. "
        } else {
            n += "No sustained focus blocks were detected — your attention remained fragmented throughout the day. "
        }

        if s.lateNightMinutes > 20 {
            n += "Screen activity continued past midnight for \(s.lateNightMinutes) minutes."
        } else if s.lateNightMinutes > 0 {
            n += "A small amount of late-night activity was detected."
        } else {
            n += "Your screen went quiet at a healthy hour."
        }

        return n
    }

    private func buildPoem(_ s: BehavioralSummary) -> String {
        let ratio = Double(s.productiveMinutes) / Double(max(1, s.totalScreenMinutes))
        let isCalm = s.pickupCount < 40 && s.appSwitchCount < 70
        let isLateNight = s.lateNightMinutes > 30

        if ratio > 0.45 && isCalm && !isLateNight {
            return "A day shaped by intention, not impulse."
        }
        if ratio > 0.3 && !isLateNight {
            return "Moments of depth, pulled between focus and distraction."
        }
        if isLateNight && ratio < 0.2 {
            return "A day that drifted — reactive, restless, late into the night."
        }
        if s.pickupCount > 80 {
            return "Constant reaching. The phone shaped the day more than you did."
        }
        return "A day of contrasts — some grounded moments, some scattered ones."
    }

    // MARK: - Helpers

    private func appNames(_ apps: [AppUsageRecord]) -> String {
        switch apps.count {
        case 0: return ""
        case 1: return apps[0].displayName
        default: return apps.map(\.displayName).joined(separator: " and ")
        }
    }
}
