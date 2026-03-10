import { useState, useEffect } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Smartphone, BarChart3, Target, Moon, Hand } from "lucide-react";

const SYNC_STEPS = [
  { icon: Smartphone, label: "Screen time", sublabel: "Total daily usage" },
  { icon: BarChart3, label: "App usage", sublabel: "Category breakdown" },
  { icon: Target, label: "Focus sessions", sublabel: "Deep work blocks" },
  { icon: Moon, label: "Sleep-window proxy", sublabel: "Late-night patterns" },
  { icon: Hand, label: "Pickup behavior", sublabel: "Interaction frequency" },
];

export default function SignalSyncScreen({ onNext }) {
  const [activeStep, setActiveStep] = useState(-1);
  const [done, setDone] = useState(false);

  useEffect(() => {
    const timers = [];
    SYNC_STEPS.forEach((_, i) => {
      timers.push(setTimeout(() => setActiveStep(i), 400 + i * 600));
    });
    timers.push(setTimeout(() => setDone(true), 400 + SYNC_STEPS.length * 600 + 400));
    return () => timers.forEach(clearTimeout);
  }, []);

  return (
    <div className="relative w-full h-full flex flex-col items-center px-6 pt-14 pb-8 overflow-hidden">
      {/* Ambient background */}
      <div className="absolute inset-0 pointer-events-none overflow-hidden">
        <div
          className="absolute top-1/3 left-1/2 -translate-x-1/2 -translate-y-1/2 w-64 h-64 rounded-full bg-gradient-to-br from-glow-purple via-glow-blue to-glow-teal blur-3xl opacity-20"
          style={{ animation: "float 8s ease-in-out infinite" }}
        />
      </div>

      <motion.div
        initial={{ opacity: 0, y: 16 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.5 }}
        className="relative z-10 flex-1 flex flex-col w-full"
      >
        <h2 className="text-3xl font-bold text-white tracking-tight">
          Reading today's signals
        </h2>
        <p className="text-sm text-white/40 mt-2 mb-10">
          Ingesting behavioral data from your digital day.
        </p>

        <div className="space-y-1 mb-10">
          {SYNC_STEPS.map((step, i) => {
            const Icon = step.icon;
            const isActive = i <= activeStep;
            const isCurrent = i === activeStep;

            return (
              <motion.div
                key={step.label}
                initial={{ opacity: 0, x: -12 }}
                animate={{
                  opacity: isActive ? 1 : 0.25,
                  x: isActive ? 0 : -12,
                }}
                transition={{ duration: 0.4 }}
                className={`flex items-center gap-4 py-3.5 px-4 rounded-2xl transition-colors duration-500 ${
                  isCurrent
                    ? "bg-white/5 border border-white/10"
                    : isActive
                      ? "border border-transparent"
                      : "border border-transparent"
                }`}
              >
                <div className={`relative w-10 h-10 rounded-xl flex items-center justify-center transition-all duration-500 ${
                  isActive ? "bg-glow-purple/15" : "bg-white/5"
                }`}>
                  <Icon size={18} className={`transition-colors duration-500 ${
                    isActive ? "text-glow-purple" : "text-white/20"
                  }`} />
                  {isCurrent && (
                    <motion.div
                      className="absolute inset-0 rounded-xl border border-glow-purple/30"
                      animate={{ scale: [1, 1.15, 1], opacity: [0.5, 0, 0.5] }}
                      transition={{ duration: 1.5, repeat: Infinity }}
                    />
                  )}
                </div>

                <div className="flex-1 min-w-0">
                  <p className={`text-sm font-medium transition-colors duration-500 ${
                    isActive ? "text-white/80" : "text-white/25"
                  }`}>
                    {step.label}
                  </p>
                  <p className={`text-xs transition-colors duration-500 ${
                    isActive ? "text-white/35" : "text-white/15"
                  }`}>
                    {step.sublabel}
                  </p>
                </div>

                <AnimatePresence>
                  {isActive && !isCurrent && (
                    <motion.div
                      initial={{ scale: 0, opacity: 0 }}
                      animate={{ scale: 1, opacity: 1 }}
                      className="w-5 h-5 rounded-full bg-glow-purple/20 flex items-center justify-center"
                    >
                      <div className="w-2 h-2 rounded-full bg-glow-purple" />
                    </motion.div>
                  )}
                </AnimatePresence>

                {isCurrent && (
                  <div className="w-5 h-5 flex items-center justify-center">
                    <motion.div
                      className="w-2 h-2 rounded-full bg-glow-purple"
                      animate={{ opacity: [1, 0.3, 1] }}
                      transition={{ duration: 0.8, repeat: Infinity }}
                    />
                  </div>
                )}
              </motion.div>
            );
          })}
        </div>

        <div className="mt-auto">
          <AnimatePresence>
            {done && (
              <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.5 }}
              >
                <p className="text-center text-sm text-white/40 mb-4">
                  All signals captured.
                </p>
                <button
                  onClick={onNext}
                  className="w-full py-3.5 rounded-2xl bg-white/10 backdrop-blur-sm border border-white/15 text-white font-medium text-base tracking-wide hover:bg-white/15 transition-all duration-300 shadow-lg shadow-glow-purple/10"
                >
                  Continue
                </button>
              </motion.div>
            )}
          </AnimatePresence>
        </div>
      </motion.div>
    </div>
  );
}
