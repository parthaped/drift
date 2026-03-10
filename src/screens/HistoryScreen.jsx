import { motion } from "framer-motion";
import { HISTORY_DATA } from "../data/mockBehaviorData";
import { getStatusColor } from "../lib/scoreAlignment";
import { generateHistoryInsight } from "../lib/generateInsights";

export default function HistoryScreen({ onReset }) {
  const historyInsight = generateHistoryInsight(HISTORY_DATA);

  return (
    <div className="w-full h-full flex flex-col px-6 pt-14 pb-8 overflow-y-auto scrollbar-hide">
      <motion.div
        initial={{ opacity: 0, y: 16 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.5 }}
        className="flex-1 flex flex-col"
      >
        <h2 className="text-3xl font-bold text-white tracking-tight">
          This Week
        </h2>
        <p className="text-sm text-white/40 mt-2 mb-8">
          Your recent trajectory at a glance.
        </p>

        {/* Dot chart */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.2, duration: 0.5 }}
          className="bg-white/5 backdrop-blur-sm border border-white/8 rounded-3xl p-6 mb-6"
        >
          {/* Score bars */}
          <div className="flex items-end justify-between gap-3 h-36 mb-4">
            {HISTORY_DATA.map((day, i) => {
              const color = getStatusColor(day.score);
              const height = `${day.score}%`;
              return (
                <div key={day.day} className="flex-1 flex flex-col items-center gap-2">
                  <motion.div
                    initial={{ height: 0, opacity: 0 }}
                    animate={{ height, opacity: 1 }}
                    transition={{ delay: 0.4 + i * 0.1, duration: 0.6, ease: "easeOut" }}
                    className="w-full max-w-[36px] rounded-xl relative overflow-hidden"
                    style={{
                      background: `linear-gradient(to top, ${color.main}20, ${color.main}80)`,
                    }}
                  >
                    <div
                      className="absolute inset-x-0 top-0 h-1 rounded-full"
                      style={{ backgroundColor: color.main }}
                    />
                  </motion.div>
                </div>
              );
            })}
          </div>

          {/* Day labels + scores */}
          <div className="flex justify-between gap-3">
            {HISTORY_DATA.map((day) => {
              const color = getStatusColor(day.score);
              return (
                <div key={day.day} className="flex-1 text-center">
                  <p className="text-xs text-white/30 mb-0.5">{day.day}</p>
                  <p className="text-xs font-semibold tabular-nums" style={{ color: color.main }}>
                    {day.score}
                  </p>
                </div>
              );
            })}
          </div>
        </motion.div>

        {/* Day detail cards */}
        <div className="space-y-2 mb-6">
          {HISTORY_DATA.map((day, i) => {
            const color = getStatusColor(day.score);
            return (
              <motion.div
                key={day.day}
                initial={{ opacity: 0, y: 8 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 0.6 + i * 0.08, duration: 0.3 }}
                className="flex items-center justify-between bg-white/5 border border-white/8 rounded-xl px-4 py-3"
              >
                <div className="flex items-center gap-3">
                  <div
                    className="w-2.5 h-2.5 rounded-full"
                    style={{ backgroundColor: color.main }}
                  />
                  <span className="text-sm text-white/60">{day.day}</span>
                </div>
                <div className="flex items-center gap-3">
                  <span className="text-xs text-white/30">{day.label}</span>
                  <span
                    className="text-sm font-semibold tabular-nums"
                    style={{ color: color.main }}
                  >
                    {day.score}%
                  </span>
                </div>
              </motion.div>
            );
          })}
        </div>

        {/* Weekly insight */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 1.0 }}
          className="bg-white/5 border border-white/8 rounded-2xl p-4 mb-6"
        >
          <p className="text-xs text-white/30 uppercase tracking-widest mb-2">
            Weekly reflection
          </p>
          <p className="text-sm text-white/50 leading-relaxed italic">
            {historyInsight}
          </p>
        </motion.div>

        <div className="mt-auto">
          <button
            onClick={onReset}
            className="w-full py-3.5 rounded-2xl bg-white/5 backdrop-blur-sm border border-white/10 text-white/60 font-medium text-base tracking-wide hover:bg-white/10 hover:text-white/80 transition-all duration-300"
          >
            Start Over
          </button>
        </div>
      </motion.div>
    </div>
  );
}
