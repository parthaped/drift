import { useState } from "react";
import { motion } from "framer-motion";
import { Plus } from "lucide-react";
import TraitChip from "../components/TraitChip";

const TRAITS = [
  "Focused", "Calm", "Disciplined", "Healthy", "Present",
  "Consistent", "Intentional", "Creative", "Courageous", "Kind",
];

export default function IdentityScreen({ onNext, traits, setTraits }) {
  const [customTrait, setCustomTrait] = useState("");

  const toggleTrait = (trait) => {
    if (traits.includes(trait)) {
      setTraits(traits.filter((t) => t !== trait));
    } else if (traits.length < 5) {
      setTraits([...traits, trait]);
    }
  };

  const addCustom = () => {
    const trimmed = customTrait.trim();
    if (trimmed && !traits.includes(trimmed) && traits.length < 5) {
      setTraits([...traits, trimmed]);
      setCustomTrait("");
    }
  };

  const handleKeyDown = (e) => {
    if (e.key === "Enter") addCustom();
  };

  return (
    <div className="w-full h-full flex flex-col px-6 pt-14 pb-8 overflow-y-auto scrollbar-hide">
      <motion.div
        initial={{ opacity: 0, y: 16 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.5 }}
        className="flex-1 flex flex-col"
      >
        <h2 className="text-3xl font-bold text-white tracking-tight">
          Who are you becoming?
        </h2>
        <p className="text-sm text-white/40 mt-2 mb-8">
          Choose 3 to 5 traits that define your future self.
        </p>

        <div className="flex flex-wrap gap-3 mb-8">
          {TRAITS.map((trait, i) => (
            <TraitChip
              key={trait}
              label={trait}
              selected={traits.includes(trait)}
              onClick={() => toggleTrait(trait)}
              index={i}
            />
          ))}
        </div>

        <div className="flex gap-2 mb-8">
          <input
            type="text"
            value={customTrait}
            onChange={(e) => setCustomTrait(e.target.value)}
            onKeyDown={handleKeyDown}
            placeholder="Add your own trait..."
            maxLength={20}
            className="flex-1 bg-white/5 border border-white/10 rounded-xl px-4 py-2.5 text-sm text-white placeholder-white/25 outline-none focus:border-glow-purple/40 transition-colors"
          />
          <button
            onClick={addCustom}
            disabled={!customTrait.trim() || traits.length >= 5}
            className="w-10 h-10 rounded-xl bg-white/5 border border-white/10 flex items-center justify-center text-white/40 hover:text-white/70 hover:bg-white/10 transition-all disabled:opacity-30"
          >
            <Plus size={18} />
          </button>
        </div>

        {traits.length > 0 && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            className="mb-8"
          >
            <p className="text-xs text-white/30 mb-2 uppercase tracking-widest">
              Your identity
            </p>
            <p className="text-base text-white/70 font-light leading-relaxed">
              {traits.join(" · ")}
            </p>
          </motion.div>
        )}

        <div className="mt-auto">
          <button
            onClick={onNext}
            disabled={traits.length < 3}
            className="w-full py-3.5 rounded-2xl bg-white/10 backdrop-blur-sm border border-white/15 text-white font-medium text-base tracking-wide hover:bg-white/15 transition-all duration-300 disabled:opacity-30 disabled:cursor-not-allowed shadow-lg shadow-glow-purple/10"
          >
            Continue
          </button>
          <p className="text-center text-xs text-white/25 mt-3">
            {traits.length}/5 selected {traits.length < 3 && `· ${3 - traits.length} more needed`}
          </p>
        </div>
      </motion.div>
    </div>
  );
}
