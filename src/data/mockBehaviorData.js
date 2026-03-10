const APP_CATEGORIES = {
  socialMedia: ["Instagram", "TikTok", "X / Twitter"],
  entertainment: ["YouTube", "Spotify"],
  productivity: ["Notion", "Calendar"],
  messaging: ["Messages", "Slack", "Gmail"],
  browsing: ["Safari"],
};

export const PROFILES = {
  aligned: {
    id: "aligned",
    label: "Mostly Aligned",
    date: "Today",
    summary: {
      totalScreenTime: 185,
      socialMediaMinutes: 18,
      entertainmentMinutes: 22,
      productivityMinutes: 95,
      messagingMinutes: 30,
      browsingMinutes: 20,
      lateNightMinutes: 0,
      pickupCount: 28,
      appSwitchFrequency: 45,
      focusSessions: 4,
      longestFocusBlock: 52,
      firstPickupTime: "7:15 AM",
      lastActivityTime: "10:20 PM",
      calendarAdherence: 88,
    },
    apps: [
      { name: "Notion", minutes: 62, category: "productivity", icon: "📝" },
      { name: "Calendar", minutes: 33, category: "productivity", icon: "📅" },
      { name: "Slack", minutes: 18, category: "messaging", icon: "💬" },
      { name: "Safari", minutes: 20, category: "browsing", icon: "🧭" },
      { name: "Spotify", minutes: 22, category: "entertainment", icon: "🎵" },
      { name: "Instagram", minutes: 10, category: "socialMedia", icon: "📷" },
      { name: "Messages", minutes: 8, category: "messaging", icon: "💬" },
      { name: "Gmail", minutes: 4, category: "messaging", icon: "📧" },
      { name: "YouTube", minutes: 0, category: "entertainment", icon: "▶️" },
      { name: "TikTok", minutes: 3, category: "socialMedia", icon: "🎵" },
      { name: "X / Twitter", minutes: 5, category: "socialMedia", icon: "𝕏" },
    ],
    sleepWindow: { bedtime: "10:30 PM", wake: "6:45 AM" },
    workHourDistractions: 12,
  },

  unsteady: {
    id: "unsteady",
    label: "Unsteady Day",
    date: "Yesterday",
    summary: {
      totalScreenTime: 312,
      socialMediaMinutes: 78,
      entertainmentMinutes: 65,
      productivityMinutes: 72,
      messagingMinutes: 55,
      browsingMinutes: 42,
      lateNightMinutes: 35,
      pickupCount: 64,
      appSwitchFrequency: 112,
      focusSessions: 2,
      longestFocusBlock: 28,
      firstPickupTime: "6:40 AM",
      lastActivityTime: "12:15 AM",
      calendarAdherence: 55,
    },
    apps: [
      { name: "Instagram", minutes: 42, category: "socialMedia", icon: "📷" },
      { name: "Notion", minutes: 45, category: "productivity", icon: "📝" },
      { name: "YouTube", minutes: 38, category: "entertainment", icon: "▶️" },
      { name: "Slack", minutes: 32, category: "messaging", icon: "💬" },
      { name: "Calendar", minutes: 27, category: "productivity", icon: "📅" },
      { name: "Spotify", minutes: 27, category: "entertainment", icon: "🎵" },
      { name: "Safari", minutes: 42, category: "browsing", icon: "🧭" },
      { name: "TikTok", minutes: 22, category: "socialMedia", icon: "🎵" },
      { name: "Messages", minutes: 15, category: "messaging", icon: "💬" },
      { name: "X / Twitter", minutes: 14, category: "socialMedia", icon: "𝕏" },
      { name: "Gmail", minutes: 8, category: "messaging", icon: "📧" },
    ],
    sleepWindow: { bedtime: "12:30 AM", wake: "7:10 AM" },
    workHourDistractions: 38,
  },

  drifting: {
    id: "drifting",
    label: "Drifting Day",
    date: "2 days ago",
    summary: {
      totalScreenTime: 468,
      socialMediaMinutes: 165,
      entertainmentMinutes: 120,
      productivityMinutes: 35,
      messagingMinutes: 88,
      browsingMinutes: 60,
      lateNightMinutes: 85,
      pickupCount: 112,
      appSwitchFrequency: 198,
      focusSessions: 0,
      longestFocusBlock: 12,
      firstPickupTime: "5:50 AM",
      lastActivityTime: "2:30 AM",
      calendarAdherence: 20,
    },
    apps: [
      { name: "TikTok", minutes: 82, category: "socialMedia", icon: "🎵" },
      { name: "Instagram", minutes: 55, category: "socialMedia", icon: "📷" },
      { name: "YouTube", minutes: 75, category: "entertainment", icon: "▶️" },
      { name: "Safari", minutes: 60, category: "browsing", icon: "🧭" },
      { name: "Spotify", minutes: 45, category: "entertainment", icon: "🎵" },
      { name: "Messages", minutes: 42, category: "messaging", icon: "💬" },
      { name: "Slack", minutes: 28, category: "messaging", icon: "💬" },
      { name: "X / Twitter", minutes: 28, category: "socialMedia", icon: "𝕏" },
      { name: "Notion", minutes: 20, category: "productivity", icon: "📝" },
      { name: "Gmail", minutes: 18, category: "messaging", icon: "📧" },
      { name: "Calendar", minutes: 15, category: "productivity", icon: "📅" },
    ],
    sleepWindow: { bedtime: "2:45 AM", wake: "9:30 AM" },
    workHourDistractions: 72,
  },
};

export const HISTORY_DATA = [
  { day: "Mon", score: 74, label: "Aligned" },
  { day: "Tue", score: 52, label: "Unsteady" },
  { day: "Wed", score: 31, label: "Drifting" },
  { day: "Thu", score: 68, label: "Unsteady" },
  { day: "Fri", score: 78, label: "Aligned" },
];

export const PROFILE_IDS = ["aligned", "unsteady", "drifting"];

export function getProfile(id) {
  return PROFILES[id] || PROFILES.aligned;
}

export function formatMinutes(min) {
  if (min < 60) return `${min}m`;
  const h = Math.floor(min / 60);
  const m = min % 60;
  return m > 0 ? `${h}h ${m}m` : `${h}h`;
}

export { APP_CATEGORIES };
