import { motion } from "framer-motion";
import { formatMinutes } from "../data/mockBehaviorData";

export default function AppUsageRow({ app, maxMinutes, index = 0 }) {
  const barWidth = maxMinutes > 0 ? (app.minutes / maxMinutes) * 100 : 0;

  return (
    <motion.div
      initial={{ opacity: 0, x: -8 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ delay: 0.05 + index * 0.04, duration: 0.3 }}
      className="flex items-center gap-3"
    >
      <span className="text-base w-7 text-center">{app.icon}</span>
      <div className="flex-1 min-w-0">
        <div className="flex items-center justify-between mb-1">
          <span className="text-xs text-white/50 truncate">{app.name}</span>
          <span className="text-xs text-white/40 tabular-nums ml-2 shrink-0">
            {formatMinutes(app.minutes)}
          </span>
        </div>
        <div className="h-1 bg-white/5 rounded-full overflow-hidden">
          <motion.div
            initial={{ width: 0 }}
            animate={{ width: `${barWidth}%` }}
            transition={{ delay: 0.2 + index * 0.04, duration: 0.6, ease: "easeOut" }}
            className="h-full rounded-full"
            style={{
              background: app.category === "socialMedia"
                ? "linear-gradient(to right, #f87171, #ec4899)"
                : app.category === "entertainment"
                  ? "linear-gradient(to right, #fbbf24, #f59e0b)"
                  : app.category === "productivity"
                    ? "linear-gradient(to right, #34d399, #2dd4bf)"
                    : "linear-gradient(to right, #6366f1, #8b5cf6)",
            }}
          />
        </div>
      </div>
    </motion.div>
  );
}
