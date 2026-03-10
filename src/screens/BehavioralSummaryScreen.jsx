import { useMemo } from "react";
import { motion } from "framer-motion";
import { formatMinutes } from "../data/mockBehaviorData";
import { generateBehavioralNarrative, generateDaySummaryPoem } from "../lib/generateInsights";
import AppUsageRow from "../components/AppUsageRow";

export default function BehavioralSummaryScreen({ onNext, profile }) {
  const { summary, apps, sleepWindow } = profile;
  const sortedApps = useMemo(
    () => [...apps].sort((a, b) => b.minutes - a.minutes).filter((a) => a.minutes > 0),
    [apps],
  );
  const maxAppMinutes = sortedApps[0]?.minutes || 1;
  const topApps = sortedApps.slice(0, 5);

  const narrative = useMemo(() => generateBehavioralNarrative(profile), [profile]);
  const poem = useMemo(() => generateDaySummaryPoem(profile), [profile]);

  const prodRatio = Math.round((summary.productivityMinutes / Math.max(1, summary.totalScreenTime)) * 100);

  return (
    <div className="w-full h-full flex flex-col px-6 pt-14 pb-8 overflow-y-auto scrollbar-hide">
      <motion.div
        initial={{ opacity: 0, y: 16 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.5 }}
        className="flex-1 flex flex-col"
      >
        <h2 className="text-3xl font-bold text-white tracking-tight">
          The shape of your day
        </h2>
        <motion.p
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.3 }}
          className="text-sm text-white/50 mt-3 mb-7 italic leading-relaxed"
        >
          {poem}
        </motion.p>

        {/* Time composition arc */}
        <motion.div
          initial={{ opacity: 0, scale: 0.95 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ delay: 0.2, duration: 0.5 }}
          className="relative bg-white/[0.03] backdrop-blur-sm border border-white/[0.06] rounded-3xl p-5 mb-5"
        >
          <div className="flex items-center justify-between mb-4">
            <div>
              <p className="text-2xl font-bold text-white tabular-nums">
                {formatMinutes(summary.totalScreenTime)}
              </p>
              <p className="text-xs text-white/30 mt-0.5">screen time</p>
            </div>
            <div className="text-right">
              <p className="text-lg font-semibold text-glow-purple tabular-nums">
                {prodRatio}%
              </p>
              <p className="text-xs text-white/30 mt-0.5">intentional</p>
            </div>
          </div>

          {/* Category composition bar */}
          <div className="h-2 rounded-full overflow-hidden flex">
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: `${(summary.productivityMinutes / summary.totalScreenTime) * 100}%` }}
              transition={{ delay: 0.4, duration: 0.8 }}
              className="h-full bg-gradient-to-r from-emerald-400 to-teal-400"
            />
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: `${(summary.messagingMinutes / summary.totalScreenTime) * 100}%` }}
              transition={{ delay: 0.5, duration: 0.8 }}
              className="h-full bg-gradient-to-r from-indigo-400 to-violet-400"
            />
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: `${(summary.entertainmentMinutes / summary.totalScreenTime) * 100}%` }}
              transition={{ delay: 0.6, duration: 0.8 }}
              className="h-full bg-gradient-to-r from-amber-400 to-orange-400"
            />
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: `${(summary.socialMediaMinutes / summary.totalScreenTime) * 100}%` }}
              transition={{ delay: 0.7, duration: 0.8 }}
              className="h-full bg-gradient-to-r from-rose-400 to-pink-400"
            />
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: `${(summary.browsingMinutes / summary.totalScreenTime) * 100}%` }}
              transition={{ delay: 0.8, duration: 0.8 }}
              className="h-full bg-white/15"
            />
          </div>

          {/* Legend */}
          <div className="flex flex-wrap gap-x-4 gap-y-1.5 mt-3">
            <Legend color="bg-emerald-400" label="Productive" value={formatMinutes(summary.productivityMinutes)} />
            <Legend color="bg-indigo-400" label="Messaging" value={formatMinutes(summary.messagingMinutes)} />
            <Legend color="bg-amber-400" label="Entertainment" value={formatMinutes(summary.entertainmentMinutes)} />
            <Legend color="bg-rose-400" label="Social" value={formatMinutes(summary.socialMediaMinutes)} />
          </div>
        </motion.div>

        {/* Behavioral texture */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.5 }}
          className="grid grid-cols-2 gap-3 mb-5"
        >
          <TextureCard
            value={summary.focusSessions}
            unit={summary.focusSessions === 1 ? "session" : "sessions"}
            label="deep focus"
            sublabel={summary.longestFocusBlock > 0 ? `${summary.longestFocusBlock}m longest` : "none detected"}
            index={0}
          />
          <TextureCard
            value={summary.pickupCount}
            unit="pickups"
            label="phone"
            sublabel={`first at ${summary.firstPickupTime}`}
            index={1}
          />
          <TextureCard
            value={summary.lateNightMinutes > 0 ? formatMinutes(summary.lateNightMinutes) : "—"}
            label="after midnight"
            sublabel={`last: ${summary.lastActivityTime}`}
            index={2}
          />
          <TextureCard
            value={sleepWindow.bedtime}
            label="wind-down"
            sublabel={`wake ${sleepWindow.wake}`}
            index={3}
          />
        </motion.div>

        {/* Top apps */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.6 }}
          className="mb-6"
        >
          <p className="text-xs text-white/25 uppercase tracking-widest mb-3">
            Where your attention went
          </p>
          <div className="bg-white/[0.03] backdrop-blur-sm border border-white/[0.06] rounded-2xl px-4 py-3 space-y-3">
            {topApps.map((app, i) => (
              <AppUsageRow key={app.name} app={app} maxMinutes={maxAppMinutes} index={i} />
            ))}
          </div>
        </motion.div>

        {/* Narrative */}
        <motion.div
          initial={{ opacity: 0, y: 8 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.8 }}
          className="bg-white/[0.03] border border-white/[0.06] rounded-2xl p-4 mb-6"
        >
          <p className="text-sm text-white/40 leading-relaxed">
            {narrative}
          </p>
        </motion.div>

        <div className="mt-auto pt-2">
          <button
            onClick={onNext}
            className="w-full py-3.5 rounded-2xl bg-gradient-to-r from-glow-purple/20 to-glow-blue/20 backdrop-blur-sm border border-white/10 text-white font-medium text-base tracking-wide hover:from-glow-purple/30 hover:to-glow-blue/30 transition-all duration-300 shadow-lg shadow-glow-purple/10"
          >
            See My Alignment
          </button>
        </div>
      </motion.div>
    </div>
  );
}

function Legend({ color, label, value }) {
  return (
    <div className="flex items-center gap-1.5">
      <div className={`w-1.5 h-1.5 rounded-full ${color}`} />
      <span className="text-[10px] text-white/30">{label}</span>
      <span className="text-[10px] text-white/45 tabular-nums">{value}</span>
    </div>
  );
}

function TextureCard({ value, unit, label, sublabel, index = 0 }) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 8 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay: 0.5 + index * 0.08, duration: 0.35 }}
      className="bg-white/[0.03] border border-white/[0.06] rounded-2xl p-4"
    >
      <div className="flex items-baseline gap-1.5">
        <span className="text-xl font-bold text-white/80 tabular-nums">{value}</span>
        {unit && <span className="text-xs text-white/25">{unit}</span>}
      </div>
      <p className="text-xs text-white/35 mt-1">{label}</p>
      {sublabel && <p className="text-[10px] text-white/20 mt-0.5">{sublabel}</p>}
    </motion.div>
  );
}
