import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Settings2 } from "lucide-react";
import { PROFILES, PROFILE_IDS } from "../data/mockBehaviorData";

const PROFILE_META = {
  aligned: { emoji: "◉", desc: "High focus, low distraction, early wind-down" },
  unsteady: { emoji: "◎", desc: "Mixed signals, some drift, late-night activity" },
  drifting: { emoji: "○", desc: "Heavy scrolling, fragmented, reactive patterns" },
};

export default function DemoSwitcher({ profileId, setProfileId }) {
  const [open, setOpen] = useState(false);

  return (
    <>
      {/* Toggle button */}
      <button
        onClick={() => setOpen((o) => !o)}
        className={`absolute top-3 right-3 z-[60] w-8 h-8 rounded-xl flex items-center justify-center transition-all duration-300 ${
          open
            ? "bg-white/10 text-white/60"
            : "bg-transparent text-white/15 hover:text-white/30"
        }`}
        title="Switch demo profile"
      >
        <Settings2 size={14} />
      </button>

      {/* Panel */}
      <AnimatePresence>
        {open && (
          <motion.div
            initial={{ opacity: 0, y: -8, scale: 0.95 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: -8, scale: 0.95 }}
            transition={{ duration: 0.2 }}
            className="absolute top-12 right-3 z-[60] w-[220px] bg-drift-800/95 backdrop-blur-xl border border-white/10 rounded-2xl p-3 shadow-2xl shadow-black/40"
          >
            <p className="text-[10px] text-white/25 uppercase tracking-widest px-1 mb-2">
              Demo profile
            </p>
            <div className="space-y-1">
              {PROFILE_IDS.map((id) => {
                const active = id === profileId;
                const p = PROFILES[id];
                const meta = PROFILE_META[id];
                const dotColor =
                  id === "aligned" ? "text-status-aligned"
                    : id === "unsteady" ? "text-status-unsteady"
                      : "text-status-drifting";

                return (
                  <button
                    key={id}
                    onClick={() => { setProfileId(id); setOpen(false); }}
                    className={`w-full text-left px-3 py-2.5 rounded-xl transition-all duration-200 ${
                      active
                        ? "bg-white/8 border border-white/10"
                        : "border border-transparent hover:bg-white/5"
                    }`}
                  >
                    <div className="flex items-center gap-2.5">
                      <span className={`text-sm ${dotColor}`}>{meta.emoji}</span>
                      <div className="min-w-0">
                        <p className={`text-xs font-medium ${active ? "text-white/80" : "text-white/50"}`}>
                          {p.label}
                        </p>
                        <p className="text-[10px] text-white/25 truncate mt-0.5">
                          {meta.desc}
                        </p>
                      </div>
                    </div>
                  </button>
                );
              })}
            </div>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Click-away backdrop */}
      {open && (
        <div
          className="absolute inset-0 z-[59]"
          onClick={() => setOpen(false)}
        />
      )}
    </>
  );
}
