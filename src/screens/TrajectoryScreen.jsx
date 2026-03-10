import { useMemo } from "react";
import { motion } from "framer-motion";
import { Zap, AlertTriangle, Compass } from "lucide-react";
import ReflectionCard from "../components/ReflectionCard";
import { scoreAlignment, getStatusColor, getStatusLabel } from "../lib/scoreAlignment";
import { generateInsights } from "../lib/generateInsights";

export default function TrajectoryScreen({ onNext, onReset, traits, profile }) {
  const result = useMemo(
    () => scoreAlignment(traits, profile.summary),
    [traits, profile],
  );
  const color = getStatusColor(result.total);
  const insights = useMemo(
    () => generateInsights(result.breakdown, result.total, profile, traits, result.traitBreakdown),
    [result, profile, traits],
  );

  const progress = result.total / 100;

  const strongestTrait = result.traitBreakdown[0];
  const weakestTrait = result.traitBreakdown[result.traitBreakdown.length - 1];

  return (
    <div className="w-full h-full flex flex-col px-6 pt-14 pb-8 overflow-y-auto scrollbar-hide">
      <motion.div
        initial={{ opacity: 0, y: 16 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.5 }}
        className="flex-1 flex flex-col"
      >
        <h2 className="text-3xl font-bold text-white tracking-tight">
          Trajectory
        </h2>
        <p className="text-sm text-white/40 mt-2 mb-6">
          Where your behavior is taking you.
        </p>

        {/* Trajectory visual */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.3, duration: 0.6 }}
          className="relative bg-white/[0.03] backdrop-blur-sm border border-white/[0.06] rounded-3xl p-5 mb-5 overflow-hidden"
        >
          {/* State labels */}
          <div className="flex justify-between mb-1">
            <div>
              <p className="text-[10px] text-white/20 uppercase tracking-widest mb-0.5">Right now</p>
              <p className="text-sm text-white/45 font-medium">{insights.currentState}</p>
            </div>
            <div className="text-right">
              <p className="text-[10px] text-white/20 uppercase tracking-widest mb-0.5">Becoming</p>
              <p className="text-sm font-medium" style={{ color: color.main }}>
                {insights.futureState}
              </p>
            </div>
          </div>

          {/* Path */}
          <div className="relative h-2.5 bg-white/[0.04] rounded-full my-4">
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: `${progress * 100}%` }}
              transition={{ delay: 0.5, duration: 1.2, ease: "easeOut" }}
              className="absolute inset-y-0 left-0 rounded-full"
              style={{ background: `linear-gradient(to right, ${color.main}30, ${color.main})` }}
            />
            <motion.div
              initial={{ left: "0%" }}
              animate={{ left: `${progress * 100}%` }}
              transition={{ delay: 0.5, duration: 1.2, ease: "easeOut" }}
              className="absolute top-1/2 -translate-y-1/2 -translate-x-1/2"
            >
              <div
                className="w-4.5 h-4.5 rounded-full border-2 border-drift-900"
                style={{
                  backgroundColor: color.main,
                  boxShadow: `0 0 20px ${color.glow}, 0 0 6px ${color.main}`,
                  width: 18,
                  height: 18,
                }}
              />
            </motion.div>
          </div>

          {/* Trait pills with individual alignment */}
          <div className="flex flex-wrap gap-2 mt-2">
            {result.traitBreakdown.map((tb) => {
              const tc = getStatusColor(tb.score);
              return (
                <span
                  key={tb.trait}
                  className="text-[10px] px-2.5 py-1 rounded-full border flex items-center gap-1.5"
                  style={{
                    borderColor: `${tc.main}25`,
                    backgroundColor: `${tc.main}08`,
                    color: `${tc.main}cc`,
                  }}
                >
                  {tb.trait}
                  <span className="tabular-nums opacity-60">{tb.score}</span>
                </span>
              );
            })}
          </div>

          {/* Glow */}
          <div
            className="absolute -top-4 -right-4 w-24 h-24 rounded-full blur-2xl opacity-10 pointer-events-none"
            style={{ backgroundColor: color.main }}
          />
        </motion.div>

        {/* Trait insight bridge */}
        {strongestTrait && weakestTrait && strongestTrait.trait !== weakestTrait.trait && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.7 }}
            className="bg-white/[0.03] border border-white/[0.06] rounded-2xl p-4 mb-4"
          >
            <p className="text-sm text-white/40 leading-relaxed">
              Your behavior today most resembled someone becoming{" "}
              <span style={{ color: getStatusColor(strongestTrait.score).main }}>
                {strongestTrait.trait}
              </span>
              {" "}and least resembled{" "}
              <span style={{ color: getStatusColor(weakestTrait.score).main }}>
                {weakestTrait.trait}
              </span>
              . The gap is {Math.abs(strongestTrait.score - weakestTrait.score)} points.
            </p>
          </motion.div>
        )}

        {/* Reflection cards */}
        <div className="space-y-2.5 mb-5">
          <ReflectionCard
            icon={Zap}
            title="Strongest Signal"
            text={insights.positiveDriver}
            index={0}
          />
          <ReflectionCard
            icon={AlertTriangle}
            title="Largest Drift Source"
            text={insights.driftFactor}
            index={1}
          />
          <ReflectionCard
            icon={Compass}
            title="Next Step"
            text={insights.nextStep}
            index={2}
          />
        </div>

        <div className="mt-auto space-y-2">
          <button
            onClick={onNext}
            className="w-full py-3.5 rounded-2xl bg-white/8 backdrop-blur-sm border border-white/10 text-white font-medium text-base tracking-wide hover:bg-white/12 transition-all duration-300 shadow-lg shadow-glow-purple/10"
          >
            View History
          </button>
          <button
            onClick={onReset}
            className="w-full py-3 rounded-2xl text-white/30 font-medium text-sm tracking-wide hover:text-white/50 transition-all duration-300"
          >
            Start Over
          </button>
        </div>
      </motion.div>
    </div>
  );
}
