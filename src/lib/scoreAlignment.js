/**
 * Trait-aware behavioral alignment scoring engine.
 *
 * Each trait maps to reward/penalty rules over observable behavioral signals.
 * Returns overall score, per-signal breakdown, AND per-trait alignment ranking.
 */

const TRAIT_RULES = {
  Focused: {
    rewards: [
      { signal: "productivityMinutes", weight: 1.2, ideal: 90 },
      { signal: "focusSessions", weight: 1.5, ideal: 4 },
      { signal: "longestFocusBlock", weight: 1.3, ideal: 45 },
    ],
    penalties: [
      { signal: "socialMediaMinutes", weight: 1.3, threshold: 40 },
      { signal: "appSwitchFrequency", weight: 1.0, threshold: 60 },
      { signal: "workHourDistractions", weight: 1.2, threshold: 20 },
    ],
  },
  Calm: {
    rewards: [
      { signal: "focusSessions", weight: 1.0, ideal: 3 },
      { signal: "longestFocusBlock", weight: 1.0, ideal: 40 },
    ],
    penalties: [
      { signal: "pickupCount", weight: 1.4, threshold: 40 },
      { signal: "appSwitchFrequency", weight: 1.3, threshold: 70 },
      { signal: "lateNightMinutes", weight: 1.2, threshold: 15 },
    ],
  },
  Disciplined: {
    rewards: [
      { signal: "productivityMinutes", weight: 1.3, ideal: 90 },
      { signal: "focusSessions", weight: 1.2, ideal: 4 },
      { signal: "calendarAdherence", weight: 1.4, ideal: 85 },
    ],
    penalties: [
      { signal: "socialMediaMinutes", weight: 1.2, threshold: 30 },
      { signal: "entertainmentMinutes", weight: 1.0, threshold: 45 },
      { signal: "lateNightMinutes", weight: 1.0, threshold: 10 },
    ],
  },
  Healthy: {
    rewards: [
      { signal: "longestFocusBlock", weight: 0.8, ideal: 40 },
    ],
    penalties: [
      { signal: "lateNightMinutes", weight: 1.8, threshold: 10 },
      { signal: "totalScreenTime", weight: 1.2, threshold: 240 },
      { signal: "pickupCount", weight: 0.8, threshold: 50 },
    ],
  },
  Present: {
    rewards: [
      { signal: "longestFocusBlock", weight: 1.2, ideal: 45 },
    ],
    penalties: [
      { signal: "totalScreenTime", weight: 1.3, threshold: 200 },
      { signal: "socialMediaMinutes", weight: 1.4, threshold: 30 },
      { signal: "pickupCount", weight: 1.2, threshold: 40 },
      { signal: "appSwitchFrequency", weight: 1.0, threshold: 60 },
    ],
  },
  Consistent: {
    rewards: [
      { signal: "focusSessions", weight: 1.3, ideal: 3 },
      { signal: "calendarAdherence", weight: 1.5, ideal: 80 },
      { signal: "productivityMinutes", weight: 1.0, ideal: 80 },
    ],
    penalties: [
      { signal: "appSwitchFrequency", weight: 1.2, threshold: 80 },
      { signal: "lateNightMinutes", weight: 1.0, threshold: 20 },
    ],
  },
  Intentional: {
    rewards: [
      { signal: "focusSessions", weight: 1.5, ideal: 4 },
      { signal: "productivityMinutes", weight: 1.2, ideal: 90 },
      { signal: "calendarAdherence", weight: 1.3, ideal: 85 },
    ],
    penalties: [
      { signal: "socialMediaMinutes", weight: 1.3, threshold: 30 },
      { signal: "entertainmentMinutes", weight: 1.0, threshold: 40 },
      { signal: "workHourDistractions", weight: 1.4, threshold: 15 },
    ],
  },
  Creative: {
    rewards: [
      { signal: "longestFocusBlock", weight: 1.5, ideal: 50 },
      { signal: "productivityMinutes", weight: 1.0, ideal: 70 },
    ],
    penalties: [
      { signal: "appSwitchFrequency", weight: 1.3, threshold: 70 },
      { signal: "socialMediaMinutes", weight: 0.8, threshold: 50 },
    ],
  },
  Courageous: {
    rewards: [
      { signal: "focusSessions", weight: 1.2, ideal: 3 },
      { signal: "productivityMinutes", weight: 1.3, ideal: 80 },
    ],
    penalties: [
      { signal: "entertainmentMinutes", weight: 1.2, threshold: 60 },
      { signal: "socialMediaMinutes", weight: 1.0, threshold: 40 },
    ],
  },
  Kind: {
    rewards: [
      { signal: "messagingMinutes", weight: 0.6, ideal: 40 },
      { signal: "longestFocusBlock", weight: 0.8, ideal: 30 },
    ],
    penalties: [
      { signal: "lateNightMinutes", weight: 1.0, threshold: 20 },
      { signal: "totalScreenTime", weight: 0.8, threshold: 300 },
    ],
  },
};

const DEFAULT_TRAIT_RULES = {
  rewards: [
    { signal: "productivityMinutes", weight: 1.0, ideal: 80 },
    { signal: "focusSessions", weight: 1.0, ideal: 3 },
  ],
  penalties: [
    { signal: "socialMediaMinutes", weight: 1.0, threshold: 40 },
    { signal: "lateNightMinutes", weight: 1.0, threshold: 20 },
  ],
};

function computeRewardScore(value, ideal) {
  return Math.min(1, value / ideal);
}

function computePenaltyScore(value, threshold) {
  if (value <= threshold) return 0;
  return Math.min(1, (value - threshold) / (threshold * 1.5));
}

function scoreTraitAlone(trait, summary) {
  const rules = TRAIT_RULES[trait] || DEFAULT_TRAIT_RULES;
  let rTotal = 0, rWeight = 0, pTotal = 0, pWeight = 0;

  for (const r of rules.rewards) {
    const val = summary[r.signal] ?? 0;
    rTotal += computeRewardScore(val, r.ideal) * r.weight;
    rWeight += r.weight;
  }
  for (const p of rules.penalties) {
    const val = summary[p.signal] ?? 0;
    pTotal += computePenaltyScore(val, p.threshold) * p.weight;
    pWeight += p.weight;
  }

  const rNorm = rWeight > 0 ? rTotal / rWeight : 0.5;
  const pNorm = pWeight > 0 ? pTotal / pWeight : 0;
  const raw = (rNorm * 55) - (pNorm * 30) + 30;
  return Math.round(Math.min(100, Math.max(0, raw)));
}

export function scoreAlignment(traits, behaviorSummary) {
  const activeRules = traits.map((t) => TRAIT_RULES[t] || DEFAULT_TRAIT_RULES);

  let totalReward = 0, totalRewardWeight = 0;
  let totalPenalty = 0, totalPenaltyWeight = 0;
  const dimensionScores = {};

  for (const rules of activeRules) {
    for (const r of rules.rewards) {
      const val = behaviorSummary[r.signal] ?? 0;
      const score = computeRewardScore(val, r.ideal);
      totalReward += score * r.weight;
      totalRewardWeight += r.weight;
      if (!dimensionScores[r.signal]) dimensionScores[r.signal] = { reward: 0, penalty: 0 };
      dimensionScores[r.signal].reward += score * r.weight;
    }
    for (const p of rules.penalties) {
      const val = behaviorSummary[p.signal] ?? 0;
      const score = computePenaltyScore(val, p.threshold);
      totalPenalty += score * p.weight;
      totalPenaltyWeight += p.weight;
      if (!dimensionScores[p.signal]) dimensionScores[p.signal] = { reward: 0, penalty: 0 };
      dimensionScores[p.signal].penalty += score * p.weight;
    }
  }

  const rewardNorm = totalRewardWeight > 0 ? totalReward / totalRewardWeight : 0.5;
  const penaltyNorm = totalPenaltyWeight > 0 ? totalPenalty / totalPenaltyWeight : 0;
  const raw = (rewardNorm * 55) - (penaltyNorm * 30) + 30;
  const total = Math.round(Math.min(100, Math.max(0, raw)));

  const breakdown = {};
  for (const [signal, data] of Object.entries(dimensionScores)) {
    breakdown[signal] = { net: data.reward - data.penalty, reward: data.reward, penalty: data.penalty };
  }

  const traitBreakdown = traits.map((trait) => ({
    trait,
    score: scoreTraitAlone(trait, behaviorSummary),
  })).sort((a, b) => b.score - a.score);

  return { total, breakdown, traitBreakdown };
}

export function getStatusLabel(score) {
  if (score >= 70) return "Aligned";
  if (score >= 40) return "Unsteady";
  return "Drifting";
}

export function getStatusColor(score) {
  if (score >= 70) return { main: "#34d399", glow: "rgba(52, 211, 153, 0.3)" };
  if (score >= 40) return { main: "#fbbf24", glow: "rgba(251, 191, 36, 0.3)" };
  return { main: "#f87171", glow: "rgba(248, 113, 113, 0.3)" };
}
