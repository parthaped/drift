import { motion } from "framer-motion";

export default function TraitChip({ label, selected, onClick, index = 0 }) {
  return (
    <motion.button
      initial={{ opacity: 0, y: 10 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay: index * 0.05, duration: 0.3 }}
      onClick={onClick}
      className={`px-5 py-2.5 rounded-2xl text-sm font-medium transition-all duration-300 border ${
        selected
          ? "bg-white/15 border-glow-purple/60 text-white shadow-lg shadow-glow-purple/20"
          : "bg-white/5 border-white/10 text-white/60 hover:bg-white/10 hover:text-white/80"
      }`}
    >
      {label}
    </motion.button>
  );
}
