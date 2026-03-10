# Drift

**Behavioral alignment for your digital self.**

Drift is a native iOS app that reads your real device behavior — screen time, app usage, focus sessions, pickups, late-night patterns — and measures how well your digital day aligns with the person you're trying to become.

You choose the traits. Drift reads the signals. No judgment, no streaks, no app blockers. Just a quiet mirror.

---

## What It Does

1. **Choose your future self** — Pick up to 5 traits that define who you want to become: Focused, Calm, Disciplined, Healthy, Present, Creative, and more.

2. **Read your signals** — Drift uses Apple's Screen Time APIs (FamilyControls + DeviceActivity) to observe your behavioral patterns on-device. Nothing leaves your phone.

3. **Log what your phone can't see** — A "Beyond the Screen" check-in lets you log workouts, meditation, meals, hydration, sleep quality, reading, deep work, outdoor time, social connection, and more.

4. **See your alignment** — A 0–100 alignment score tells you how today's behavior maps to your chosen traits. Each trait gets its own breakdown showing what helped and what introduced drift.

5. **Track your trajectory** — A 7-day history shows your arc over time. Tap any past day to see the full breakdown: time composition, top apps, trait scores, insights, and narrative.

---

## Screenshots

<p align="center">
  <img src="docs/screenshots/welcome.png" width="280" alt="Welcome screen" />
</p>

---

## Architecture

| Layer | Stack |
|-------|-------|
| **UI** | SwiftUI, custom glassmorphic design system (`DriftTheme`) |
| **Architecture** | MVVM — ViewModels drive all state, Views are declarative |
| **Screen Time** | `FamilyControls` for auth, `DeviceActivityReport` extension for data |
| **Data Sharing** | App Groups (`UserDefaults`) between main app and extension |
| **Scoring** | Trait-aware weighted reward/penalty engine with supplementary signal bonuses |
| **Insights** | Rule-based natural language generation from behavioral dimensions |
| **Persistence** | `UserDefaults` for history snapshots (local only, no server) |
| **Project Gen** | `xcodegen` from `project.yml` |

---

## Key Screens

| Screen | Purpose |
|--------|---------|
| **Welcome** | Ambient entry with glowing orb |
| **Trait Selection** | Choose 1–5 future-self traits with detail cards |
| **Authorization** | Request Screen Time access via FamilyControls |
| **Syncing Signals** | Animated data read from device activity |
| **Today's Shape** | Behavioral summary: time composition, metrics, top apps, off-screen signal logging |
| **Alignment Result** | Score ring, status badge, scoring explanation, per-trait breakdown |
| **Trajectory** | Arc visualization with insight cards |
| **History** | 7-day trend chart, tappable day rows |
| **History Detail** | Full breakdown of any past day |

---

## Off-Screen Signals

Drift measures more than screen time. Users can log:

- **Body & Movement** — Workout, stretching/yoga, outdoor time, step estimate
- **Mind & Focus** — Meditation, reading, journaling, deep work blocks, learning
- **Nutrition & Hydration** — Meal quality, water intake, home cooking, junk food avoidance, late caffeine
- **Rest & Recovery** — Sleep quality, screen breaks, naps
- **Connection** — Quality social time IRL, calls/FaceTime, acts of kindness

Each signal has trait-specific scoring weights. A workout boosts "Healthy" more than "Creative." Meditation boosts "Calm" more than "Courageous." Late caffeine penalizes "Calm" and "Healthy."

---

## Scoring

The alignment engine computes a 0–100 score by:

1. **Reward signals** — Behavioral dimensions that align with each trait (e.g., productive minutes reward "Focused")
2. **Penalty signals** — Dimensions that introduce drift (e.g., social media penalizes "Intentional")
3. **Supplementary bonuses** — Off-screen lifestyle inputs that the phone can't observe
4. **Per-trait breakdown** — Each trait gets its own score with the top reward and penalty signal identified

Scores map to three states: **Aligned** (70+), **Unsteady** (40–69), **Drifting** (below 40).

---

## Running Locally

```bash
# Install xcodegen if needed
brew install xcodegen

# Generate the Xcode project
cd drift
xcodegen generate

# Open in Xcode
open Drift.xcodeproj
```

Build and run on an iOS 17+ simulator. On the simulator, Drift automatically uses realistic simulated behavioral data (compiled out in release builds).

---

## Privacy

- All data processed on-device via Apple's sandboxed DeviceActivityReport extension
- No servers, no accounts, no analytics
- Screen Time authorization is explicit and revocable
- Off-screen signal inputs are entirely optional

---

## Project Structure

```
drift/
├── Drift/                        # Main app target
│   ├── Components/               # Reusable UI (GlowButton, AlignmentRing, etc.)
│   ├── Models/                   # Data models (BehavioralSummary, FutureTrait, etc.)
│   ├── Services/                 # Business logic (scoring, insights, device activity)
│   ├── Theme/                    # DriftTheme design system
│   ├── ViewModels/               # MVVM view models
│   ├── Views/                    # SwiftUI screens
│   └── RootNavigationView.swift  # App navigation controller
├── DriftActivityReport/          # DeviceActivityReport extension
├── docs/                         # Video script, screenshots
└── project.yml                   # xcodegen project definition
```

---

*Drift doesn't block apps. It doesn't set timers. It doesn't punish. It shows you the shape of your day and asks one quiet question: Is this who you're becoming?*
