# Drift — AI Video Generation Script

---

## 1. Who is this for?

**Target audience:** Young adults aged 18–30 — students, early-career professionals, and digital natives who spend 4–8+ hours daily on their phones but feel a growing disconnect between how they *want* to live and how they actually spend their time.

They're not addicted in a clinical sense. They're aware. They open Screen Time, see the numbers, feel a pang of guilt, and close it. Nothing changes. The data doesn't connect to who they're trying to become.

**Context:** These users are in a formative life stage — building habits, defining identity, navigating the tension between ambition and distraction. They use productivity apps, wellness tools, and habit trackers, but nothing ties their *digital behavior* to their *personal vision*.

**Needs:** They don't need another screen time report. They need a mirror — one that reflects not just what they did, but what it says about the person they're becoming.

---

## 2. What can they perceive now that they couldn't before?

### The new sense: Behavioral Drift

Drift gives users a **proprioceptive sense for their digital self** — an awareness of where they are relative to where they want to be, measured not in steps or calories but in *patterns of attention, intention, and presence*.

Humans have a rich internal sensorium beyond the five classical senses. Proprioception tells you where your body is in space without looking. Interoception tells you what's happening inside — hunger, heartbeat, unease. **Drift creates a digital equivalent**: a felt sense of alignment or misalignment between your lived behavior and your aspirational identity.

Before Drift, a user might feel vaguely "off" after a day of scrolling but have no language or measurement for it. After Drift, they can perceive:

- **Alignment** — "My digital day matched the person I'm trying to become."
- **Drift** — "I moved away from my intentions today. Here's exactly where and why."
- **Trajectory** — "Over the past week, I'm trending toward or away from my future self."

This isn't just data visualization. It's a new perceptual channel — the ability to *feel* digital drift the way you feel physical imbalance, and to correct course before it compounds.

**Why it matters:** Without this sense, behavioral drift is invisible. Days blur together. Small compromises accumulate. By the time someone realizes they've been spending two hours a day on TikTok for six months, the habit is entrenched. Drift makes the invisible visible — daily, gently, without judgment.

---

## 3. What is the target wellness goal or behavioral change?

**Primary goal:** Identity-aligned digital behavior — closing the gap between who you say you want to be and how your phone usage reflects (or contradicts) that vision.

**Dimensions of wellness addressed:**

- **Mental wellbeing** — Reduced cognitive fragmentation from compulsive app-switching and notification reactivity. Increased sustained attention and focus capacity.
- **Emotional wellbeing** — Less guilt and anxiety about phone usage. Replaced with clarity, agency, and self-awareness. The shift from "I wasted my day" to "I can see exactly what happened and what to adjust."
- **Physical wellbeing** — Surfacing how screen patterns affect sleep (late-night usage), movement (sedentary scrolling), and recovery. Integrating off-screen signals like workouts, nutrition, hydration, and rest.
- **Social wellbeing** — Distinguishing between passive social consumption (scrolling feeds) and genuine connection (IRL time, calls, acts of kindness). Rewarding the latter.
- **Environmental wellbeing** — Encouraging time outdoors, physical presence, and engagement with the non-digital world as core alignment signals.

**The behavioral change:** Users move from *reactive* phone usage (picking up out of boredom, habit, or anxiety) to *intentional* engagement (using their device as a tool aligned with their values). The change is gradual, self-directed, and intrinsically motivated — not enforced by screen time limits or app blockers.

---

## 4. How does the tool work in everyday life?

### Story 1: Priya — The grad student reclaiming her mornings

Priya is 24, pursuing a master's in computational biology. She selected "Focused," "Disciplined," and "Healthy" as her future-self traits.

**Morning:** She wakes up and doesn't check her phone immediately. She meditates for 10 minutes, then opens Drift briefly — yesterday's alignment score was 71 (Aligned). The trait breakdown shows "Focused" scored highest because she had three deep work blocks. "Healthy" was lowest — she was on her phone until 12:30 AM.

**Afternoon:** She finishes a lab session and logs her off-screen signals: 45-minute workout, cooked lunch at home, good water intake. Drift will factor these into today's score.

**Evening:** She notices herself reaching for Instagram during a study break. She doesn't need Drift to block it — she just remembers yesterday's insight: *"Social media during work hours was your biggest drift factor."* She puts her phone in another room and reads for 20 minutes instead.

**Result:** Over three weeks, Priya's average alignment shifts from 58 to 74. Her late-night screen time drops by 40 minutes. She doesn't feel restricted — she feels like she's becoming the person she described.

---

### Story 2: Marcus — The junior designer building creative habits

Marcus is 22 and just started his first design job. He chose "Creative," "Intentional," and "Calm."

**Morning:** Marcus checks Drift after his commute. Yesterday was an Unsteady day (score: 48). The trait breakdown shows "Creative" suffered because he had zero long focus blocks — his day was fragmented across Slack, Instagram, and YouTube. But "Calm" scored relatively well because his pickup count was low.

**Midday:** During lunch, he logs: read 30 minutes of a design book, journaled for 10 minutes, learned a new Figma technique. These off-screen signals will boost his "Creative" and "Intentional" scores.

**Evening:** He reviews his trajectory view. The arc shows he's been trending upward over the past five days after a rough start to the week. The insight reads: *"Your longest focus blocks are happening later in the day. Consider protecting morning hours for creative work."*

**Result:** Marcus starts blocking his first two hours for uninterrupted design work. His "Creative" trait score climbs from 38 to 67 over two weeks. He journals about it — not because Drift told him to, but because he wants to understand the shift.

---

### Story 3: Nia — The college senior managing anxiety

Nia is 21, in her final semester, dealing with anxiety about post-graduation life. She selected "Calm," "Present," and "Kind."

**Morning:** Nia wakes up to a 62 alignment score (Unsteady). The breakdown shows "Present" was hit hardest — she had 5 hours and 20 minutes of total screen time yesterday, with 90 minutes on social media. But "Kind" scored well because she spent real time with friends and called her mom.

**Afternoon:** She has a tough day. She catches herself doom-scrolling Twitter for 40 minutes during a study break. Instead of spiraling into guilt, she opens Drift and logs her off-screen signals: she took a walk outside (25 minutes), ate a decent lunch, drank enough water. The app doesn't judge the scrolling — it contextualizes it within her whole day.

**Evening:** Drift's reflection insight reads: *"Your outdoor time and social connection anchored you today, even when screen patterns pulled toward drift."* She feels seen, not shamed.

**Result:** Over a month, Nia's relationship with her phone shifts. She still uses social media, but her pickup count drops from 80+ to around 45. She's not counting — she just feels less compulsive. The sense of drift has become intuitive.

---

## 5. How do users manage the new information via the tool?

### Data Collection

Drift collects two streams of behavioral data:

**Automatic (device signals):** Using Apple's Screen Time APIs (FamilyControls + DeviceActivity), Drift reads — but never stores raw data from — the user's device activity. It processes: total screen time, per-category breakdowns (social, entertainment, productivity, messaging), pickup count and timing, focus session duration, late-night usage patterns, and app switching frequency. All processing happens on-device via a sandboxed App Extension. No data leaves the phone.

**Manual (off-screen signals):** On the "Today's Shape" screen, users log what their phone can't see — organized into five intuitive categories: Body & Movement (workouts, steps, outdoor time), Mind & Focus (meditation, reading, deep work, learning), Nutrition & Hydration (meal quality, water intake, cooking), Rest & Recovery (sleep quality, breaks, naps), and Connection (social time IRL, calls, acts of kindness). These inputs take 30 seconds and feel like a mindful check-in, not a chore.

### Visualization & Insight Surfacing

Drift is designed to prevent information overload through progressive disclosure:

**Layer 1 — The Score (instant glance):** A single 0–100 alignment number with a glowing status ring. Aligned (70+), Unsteady (40–69), or Drifting (below 40). This is the heartbeat — users can check in 2 seconds.

**Layer 2 — Today's Shape (1-minute review):** A time composition bar showing how screen time broke down. Key texture metrics: focus sessions, pickups, late-night usage. Top apps with proportional bars. A poetic, AI-generated narrative of the day's pattern.

**Layer 3 — Trait Breakdown (deep dive):** Per-trait alignment scores with explanations. What rewarded each trait, what penalized it. Top behavioral signals driving or undermining each trait. This is where users learn *why* their score is what it is.

**Layer 4 — Trajectory (weekly arc):** A visual trajectory from current state to future self. Pattern insights that surface only when meaningful: "Your focus blocks are getting longer," "Late-night usage is creeping up this week."

**When insights surface:** Drift doesn't ping users. There are no push notifications, no streaks, no gamification. The app waits to be opened. When it is, it speaks clearly, poetically, and with respect for the user's time. Insights are generated fresh each day and contextualized against the user's chosen traits — never generic.

---

## 6. What safeguards are in place?

### Privacy & Consent

- **On-device only.** All Screen Time data is processed locally via Apple's DeviceActivityReport extension. The main app never sees raw app usage data — only aggregated behavioral summaries. No data is sent to any server, cloud, or third party.
- **Explicit authorization.** Users must grant Screen Time access through Apple's FamilyControls framework. This is a system-level permission with clear disclosure. Users can revoke it at any time in Settings.
- **Off-screen signals are voluntary.** The "Beyond the Screen" inputs are entirely optional. The app functions with screen data alone. Users choose how much of their life they want to reflect.
- **No account required.** Drift stores data locally on the device. There is no sign-up, no email collection, no analytics tracking.

### Protection from Misuse

- **No shaming mechanics.** Drift never uses red warnings, streaks, or punishment language. A "Drifting" day is described with the same calm tone as an "Aligned" day. The language is observational, not judgmental: "Social media worked against your vision of becoming Focused" — not "You spent too much time on Instagram."
- **No comparative features.** Users cannot see anyone else's scores. There are no leaderboards, no social sharing of alignment scores, no way to weaponize the data against oneself or others.
- **No addictive loops.** Drift is intentionally designed to be opened briefly and closed. There are no infinite scrolls, no feeds, no notifications. The app wants to be used for 60 seconds a day, not 60 minutes.
- **Trait selection is self-directed.** The app never tells users who they should become. It only measures alignment against traits the user chose freely. Users can reset and reselect traits at any time.

### Mental Health Considerations

- **Score context, not score obsession.** The "How Your Score Is Calculated" card is always visible, demystifying the number. Users understand that a low score isn't failure — it's information. The scoring formula is transparent: rewards, penalties, and off-screen bonuses are all explained in plain language.
- **Negative input handling.** When users report terrible sleep or late caffeine, the app doesn't catastrophize. It contextualizes: the score adjusts slightly, and the explanation notes the factor without dramatizing it.
- **No clinical claims.** Drift is a behavioral awareness tool, not a therapeutic intervention. It does not diagnose, treat, or claim to address mental health conditions. If patterns suggest a user might benefit from professional support, the app's language remains gentle and suggestive, never prescriptive.

### Edge Cases

- **Zero data days.** If a user has no screen time data (phone was off, traveling, digital detox), Drift doesn't penalize them. The sync screen shows a clear message and allows the user to proceed with off-screen signals only.
- **Extreme scores.** The scoring algorithm is capped at 0–100 with soft floors and ceilings. Off-screen bonuses are bounded (max +25) to prevent users from gaming the system by over-reporting lifestyle inputs while ignoring screen behavior.
- **Identity pressure.** The trait selection screen includes descriptions and explanations for each trait, making it a reflective exercise rather than an aspirational performance. Users are choosing *directions*, not making promises.

---

*Drift doesn't block apps. It doesn't set timers. It doesn't punish. It shows you the shape of your day and asks one quiet question: Is this who you're becoming?*
