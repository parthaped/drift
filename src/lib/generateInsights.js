const SIGNAL_LABELS = {
  totalScreenTime: "total screen time",
  socialMediaMinutes: "social media",
  entertainmentMinutes: "passive entertainment",
  productivityMinutes: "productive focus",
  messagingMinutes: "messaging",
  lateNightMinutes: "late-night screen use",
  pickupCount: "phone pickups",
  appSwitchFrequency: "app switching",
  focusSessions: "focus sessions",
  longestFocusBlock: "sustained focus",
  calendarAdherence: "schedule adherence",
  workHourDistractions: "work-hour distractions",
};

function cap(str) {
  return str.charAt(0).toUpperCase() + str.slice(1);
}

function pick(arr) {
  return arr[Math.floor(Math.random() * arr.length)];
}

function topAppsByCategory(apps, category, limit = 2) {
  return apps
    .filter((a) => a.category === category && a.minutes > 0)
    .sort((a, b) => b.minutes - a.minutes)
    .slice(0, limit);
}

function appNames(apps) {
  if (apps.length === 0) return "";
  if (apps.length === 1) return apps[0].name;
  return apps.map((a) => a.name).join(" and ");
}

function totalMinutes(apps) {
  return apps.reduce((sum, a) => sum + a.minutes, 0);
}

function buildPositiveDriver(strongest, profile, traitBreakdown) {
  const s = strongest.signal;
  const apps = profile.apps;
  const topTrait = traitBreakdown.length > 0 ? traitBreakdown[0] : null;
  const traitNote = topTrait ? `, reinforcing your vision of becoming ${topTrait.trait}` : "";

  if (s === "productivityMinutes") {
    const prodApps = topAppsByCategory(apps, "productivity");
    if (prodApps.length > 0) {
      return `Your time in ${appNames(prodApps)} created a grounding rhythm${traitNote}.`;
    }
    return `Productive focus was your strongest alignment signal today${traitNote}.`;
  }
  if (s === "focusSessions") {
    const count = profile.summary.focusSessions;
    return `${count} uninterrupted focus sessions gave your day structure and continuity${traitNote}.`;
  }
  if (s === "longestFocusBlock") {
    const mins = profile.summary.longestFocusBlock;
    return `A ${mins}-minute sustained focus block was the deepest signal of alignment today${traitNote}.`;
  }
  if (s === "calendarAdherence") {
    return `Following your planned schedule kept you converging toward intention${traitNote}.`;
  }
  if (s === "messagingMinutes") {
    return `Responsive, connected communication reflected presence and care${traitNote}.`;
  }

  return `${cap(SIGNAL_LABELS[s] || s)} was your most aligned behavioral signal today${traitNote}.`;
}

function buildDriftFactor(weakest, profile, traitBreakdown) {
  const s = weakest.signal;
  const apps = profile.apps;
  const weakTrait = traitBreakdown.length > 0 ? traitBreakdown[traitBreakdown.length - 1] : null;
  const traitNote = weakTrait ? ` This pattern works against becoming ${weakTrait.trait}.` : "";

  if (s === "socialMediaMinutes") {
    const socialApps = topAppsByCategory(apps, "socialMedia");
    const mins = totalMinutes(socialApps);
    if (socialApps.length > 0 && mins > 30) {
      return `${appNames(socialApps)} consumed ${mins} minutes of reactive scrolling, fragmenting your attention.${traitNote}`;
    }
    return `Social media introduced drift through passive consumption.${traitNote}`;
  }
  if (s === "entertainmentMinutes") {
    const entApps = topAppsByCategory(apps, "entertainment");
    if (entApps.length > 0) {
      return `${appNames(entApps)} pulled you into passive consumption, displacing intentional time.${traitNote}`;
    }
    return `Passive entertainment widened the gap between behavior and intention.${traitNote}`;
  }
  if (s === "lateNightMinutes") {
    const mins = profile.summary.lateNightMinutes;
    const last = profile.summary.lastActivityTime;
    return `${mins} minutes of screen use past midnight (last activity: ${last}) disrupted your wind-down window.${traitNote}`;
  }
  if (s === "pickupCount") {
    const count = profile.summary.pickupCount;
    return `${count} phone pickups created a compulsive interrupt pattern throughout your day.${traitNote}`;
  }
  if (s === "appSwitchFrequency") {
    const count = profile.summary.appSwitchFrequency;
    return `${count} app switches fragmented your attention into shallow, reactive bursts.${traitNote}`;
  }
  if (s === "workHourDistractions") {
    const socialApps = topAppsByCategory(apps, "socialMedia", 1);
    const appNote = socialApps.length > 0 ? ` — often to ${socialApps[0].name}` : "";
    return `${profile.summary.workHourDistractions} distracting switches during work hours${appNote} eroded your focus rhythm.${traitNote}`;
  }
  if (s === "totalScreenTime") {
    return `${formatMins(profile.summary.totalScreenTime)} of total screen time saturated your day, leaving little room for presence.${traitNote}`;
  }

  return `${cap(SIGNAL_LABELS[s] || s)} introduced drift into your behavioral pattern.${traitNote}`;
}

function formatMins(min) {
  if (min < 60) return `${min} minutes`;
  const h = Math.floor(min / 60);
  const m = min % 60;
  if (m === 0) return `${h} hours`;
  return `${h}h ${m}m`;
}

function buildReflectiveInsight(score, profile, traitBreakdown) {
  const topTrait = traitBreakdown.length > 0 ? traitBreakdown[0].trait : null;

  if (score >= 70) {
    const templates = [
      topTrait
        ? `Your digital patterns reflect genuine movement toward becoming ${topTrait}. The coherence between your choices and your identity is visible.`
        : "Your digital behavior reflects deep coherence with who you're becoming. The signal is clear.",
      `Low fragmentation and sustained focus suggest a day lived with intention, not reaction.`,
      `Today's behavioral signature is one of convergence — the distance between who you are and who you want to be narrowed.`,
    ];
    return pick(templates);
  }
  if (score >= 40) {
    const templates = [
      `Your day held both grounded stretches and reactive ones. The pull between intention and impulse is worth noticing.`,
      topTrait
        ? `Parts of your day moved toward ${topTrait}, but others pulled you into fragmented, reactive patterns. Both are real.`
        : `Some behavioral signals converged while others drifted. Awareness of the boundary is itself a form of alignment.`,
      `The tension between focused blocks and scattered usage created an unsteady rhythm. That's information, not judgment.`,
    ];
    return pick(templates);
  }
  const templates = [
    `Today's signals show a day shaped more by reaction than intention. That's okay — drift is information, not failure.`,
    topTrait
      ? `The distance between today's patterns and becoming ${topTrait} is wider than usual. Gentle recalibration starts with noticing.`
      : `Fragmented patterns and late-night usage suggest a day that moved away from your trajectory. Tomorrow is a fresh signal.`,
    `Your digital day was shaped by impulse loops — short sessions, frequent pickups, passive scrolling. The first step is seeing it clearly.`,
  ];
  return pick(templates);
}

function buildNextStep(weakest, profile) {
  const s = weakest.signal;
  const apps = profile.apps;

  if (s === "socialMediaMinutes") {
    const top = topAppsByCategory(apps, "socialMedia", 1);
    if (top.length > 0) return `Tomorrow, delay opening ${top[0].name} until after your first focus block.`;
    return `Protect your first 60 minutes tomorrow from social apps.`;
  }
  if (s === "entertainmentMinutes") {
    const top = topAppsByCategory(apps, "entertainment", 1);
    if (top.length > 0) return `Replace 30 minutes of ${top[0].name} with one intentional creative or productive session.`;
    return `Replace 30 minutes of passive watching with one intentional task.`;
  }
  if (s === "lateNightMinutes") return `Set a digital wind-down for 10:30 PM tonight. Let your screen go dark before you do.`;
  if (s === "pickupCount") return `Try one 90-minute stretch tomorrow with your phone in another room.`;
  if (s === "appSwitchFrequency") return `Batch your checking — designate two windows for messages and social instead of constant switching.`;
  if (s === "totalScreenTime") return `Introduce one screen-free hour during your most mentally sharp time.`;
  if (s === "workHourDistractions") return `Enable Focus Mode during your next deep work block to protect against work-hour drift.`;
  if (s === "focusSessions") return `Schedule one 25-minute distraction-free block first thing tomorrow.`;
  if (s === "longestFocusBlock") return `Build toward a 45-minute uninterrupted session — start with 20 and add 5 each day.`;
  if (s === "calendarAdherence") return `Tonight, plan three time blocks for tomorrow and treat them as commitments, not suggestions.`;

  return `Choose one small boundary to protect your attention tomorrow.`;
}

function deriveCurrentState(score, weakestSignal, profile) {
  if (score >= 70) return "mostly grounded, minor drift";

  const s = weakestSignal;
  if (s === "socialMediaMinutes") {
    const apps = topAppsByCategory(profile.apps, "socialMedia", 1);
    return apps.length > 0 ? `reactive, pulled by ${apps[0].name}` : "reactive, scroll-driven";
  }
  if (s === "entertainmentMinutes") return "passive, consumption-heavy";
  if (s === "lateNightMinutes") return "restless, late-night patterns";
  if (s === "pickupCount") return "compulsive, interrupt-driven";
  if (s === "appSwitchFrequency") return "fragmented, scattered";
  if (s === "totalScreenTime") return "screen-saturated, low presence";
  if (s === "workHourDistractions") return "distracted during peak hours";
  if (s === "focusSessions") return "shallow, unfocused patterns";
  if (s === "longestFocusBlock") return "unable to sustain depth";

  return "unsteady, navigating drift";
}

function deriveFutureState(traits) {
  if (traits.length === 0) return "aligned, converging";
  const adjectives = traits.slice(0, 2).map((t) => t.toLowerCase());
  return adjectives.join(", ");
}

export function generateInsights(breakdown, score, profile, traits, traitBreakdown) {
  const sorted = Object.entries(breakdown)
    .map(([signal, data]) => ({ signal, label: SIGNAL_LABELS[signal] || signal, net: data.net }))
    .sort((a, b) => b.net - a.net);

  const strongest = sorted[0];
  const weakest = sorted[sorted.length - 1];

  const tb = traitBreakdown || [];

  return {
    positiveDriver: buildPositiveDriver(strongest, profile, tb),
    driftFactor: buildDriftFactor(weakest, profile, tb),
    insight: buildReflectiveInsight(score, profile, tb),
    strongestSignal: strongest.label,
    weakestSignal: weakest.label,
    nextStep: buildNextStep(weakest, profile),
    currentState: deriveCurrentState(score, weakest.signal, profile),
    futureState: deriveFutureState(traits || []),
  };
}

export function generateBehavioralNarrative(profile) {
  const s = profile.summary;
  const apps = profile.apps;
  const topSocial = topAppsByCategory(apps, "socialMedia", 2);
  const topProd = topAppsByCategory(apps, "productivity", 2);
  const topEnt = topAppsByCategory(apps, "entertainment", 1);

  const totalH = Math.floor(s.totalScreenTime / 60);
  const totalM = s.totalScreenTime % 60;
  const timeStr = totalM > 0 ? `${totalH}h ${totalM}m` : `${totalH} hours`;

  let narrative = `Your screen was active for ${timeStr} today. `;

  if (s.productivityMinutes > s.socialMediaMinutes + s.entertainmentMinutes) {
    narrative += `Most of that time was spent in productive flow`;
    if (topProd.length > 0) narrative += ` — ${appNames(topProd)} anchored your day`;
    narrative += `. `;
  } else if (s.socialMediaMinutes > s.productivityMinutes) {
    narrative += `Social media outpaced productive time`;
    if (topSocial.length > 0) narrative += ` — ${appNames(topSocial)} drew the most attention`;
    narrative += `. `;
  } else {
    narrative += `Your time was split across categories with no dominant pattern. `;
  }

  if (s.focusSessions > 0) {
    narrative += `You entered deep focus ${s.focusSessions} time${s.focusSessions > 1 ? "s" : ""}, with your longest unbroken stretch lasting ${s.longestFocusBlock} minutes. `;
  } else {
    narrative += `No sustained focus blocks were detected — your attention remained fragmented throughout the day. `;
  }

  if (s.lateNightMinutes > 20) {
    narrative += `Screen activity continued past midnight for ${s.lateNightMinutes} minutes.`;
  } else if (s.lateNightMinutes > 0) {
    narrative += `A small amount of late-night activity was detected.`;
  } else {
    narrative += `Your screen went quiet at a healthy hour.`;
  }

  return narrative;
}

export function generateDaySummaryPoem(profile) {
  const s = profile.summary;
  const ratio = s.productivityMinutes / Math.max(1, s.totalScreenTime);
  const isCalm = s.pickupCount < 40 && s.appSwitchFrequency < 70;
  const isLateNight = s.lateNightMinutes > 30;

  if (ratio > 0.45 && isCalm && !isLateNight) {
    return "A day shaped by intention, not impulse.";
  }
  if (ratio > 0.3 && !isLateNight) {
    return "Moments of depth, pulled between focus and distraction.";
  }
  if (isLateNight && ratio < 0.2) {
    return "A day that drifted — reactive, restless, late into the night.";
  }
  if (s.pickupCount > 80) {
    return "Constant reaching. The phone shaped the day more than you did.";
  }
  return "A day of contrasts — some grounded moments, some scattered ones.";
}

export function generateHistoryInsight(historyData) {
  const scores = historyData.map((d) => d.score);
  const avg = Math.round(scores.reduce((a, b) => a + b, 0) / scores.length);
  const trend = scores[scores.length - 1] - scores[0];

  if (trend > 10) return `Your trajectory is bending toward alignment. Average: ${avg}%. The momentum is real.`;
  if (trend < -10) return `Recent days show increasing drift. Average: ${avg}%. Stay curious about what shifted.`;
  return `Steady navigation this week. Average alignment: ${avg}%. Small, consistent signals compound.`;
}
