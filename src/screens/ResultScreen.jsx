import { useMemo } from "react";
import { motion } from "framer-motion";
import { TrendingUp, TrendingDown, Lightbulb } from "lucide-react";
import AnimatedOrb from "../components/AnimatedOrb";
import ScoreRing from "../components/ScoreRing";
import { scoreAlignment, getStatusLabel, getStatusColor } from "../lib/scoreAlignment";
import { generateInsights } from "../lib/generateInsights";

export default function ResultScreen({ onNext, traits, profile }) {
  const result = useMemo(
    () => scoreAlignment(traits, profile.summary),
    [traits, profile],
  );
  const status = getStatusLabel(result.total);
  const insights = useMemo(
    () => generateInsights(result.breakdown, result.total, profile, traits, result.traitBreakdown),
    [result, profile, traits],
  );

  return (
    <div className="relative w-full h-full flex flex-col items-center px-6 pt-14 pb-8 overflow-y-auto scrollbar-hide">
      <AnimatedOrb variant="result" score={result.total} />

      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.6 }}
        className="relative z-10 flex-1 flex flex-col items-center w-full"
      >
        <h2 className="text-2xl font-bold text-white tracking-tight mb-1">
          Your Alignment
        </h2>
        <p className="text-xs text-white/30 mb-7">inferred from today's behavioral signals</p>

        <ScoreRing score={result.total} label={status} />

        {/* Per-trait alignment */}
        {result.traitBreakdown.length > 0 && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.6 }}
            className="w-full mt-7 mb-2"
          >
            <p className="text-[10px] text-white/20 uppercase tracking-widest mb-2.5 text-center">
              Trait alignment
            </p>
            <div className="flex justify-center gap-3 flex-wrap">
              {result.traitBreakdown.map((tb, i) => {
                const c = getStatusColor(tb.score);
                return (
                  <motion.div
                    key={tb.trait}
                    initial={{ opacity: 0, scale: 0.9 }}
                    animate={{ opacity: 1, scale: 1 }}
                    transition={{ delay: 0.7 + i * 0.08 }}
                    className="flex flex-col items-center gap-1"
                  >
                    <div
                      className="w-9 h-9 rounded-xl flex items-center justify-center text-xs font-bold tabular-nums border border-white/[0.06]"
                      style={{ backgroundColor: `${c.main}15`, color: c.main }}
                    >
                      {tb.score}
                    </div>
                    <span className="text-[10px] text-white/30">{tb.trait}</span>
                  </motion.div>
                );
              })}
            </div>
          </motion.div>
        )}

        {/* Insight cards */}
        <div className="w-full mt-5 space-y-2.5">
          <InsightRow
            icon={TrendingUp}
            iconClass="text-status-aligned"
            text={insights.positiveDriver}
            delay={0.9}
          />
          <InsightRow
            icon={TrendingDown}
            iconClass="text-status-drifting"
            text={insights.driftFactor}
            delay={1.05}
          />
          <InsightRow
            icon={Lightbulb}
            iconClass="text-glow-amber"
            text={insights.insight}
            delay={1.2}
            italic
          />
        </div>

        <div className="mt-auto w-full pt-5">
          <button
            onClick={onNext}
            className="w-full py-3.5 rounded-2xl bg-white/8 backdrop-blur-sm border border-white/10 text-white font-medium text-base tracking-wide hover:bg-white/12 transition-all duration-300 shadow-lg shadow-glow-purple/10"
          >
            View Trajectory
          </button>
        </div>
      </motion.div>
    </div>
  );
}

function InsightRow({ icon: Icon, iconClass, text, delay, italic = false }) {
  return (
    <motion.div
      initial={{ opacity: 0, x: -8 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ delay }}
      className="flex items-start gap-3 bg-white/[0.03] backdrop-blur-sm border border-white/[0.06] rounded-2xl p-4"
    >
      <Icon size={15} className={`${iconClass} mt-0.5 shrink-0 opacity-80`} />
      <p className={`text-sm text-white/50 leading-relaxed ${italic ? "italic" : ""}`}>
        {text}
      </p>
    </motion.div>
  );
}
