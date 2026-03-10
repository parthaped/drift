import { motion } from "framer-motion";

export default function ReflectionCard({ icon: Icon, title, text, index = 0 }) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 16 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay: 0.2 + index * 0.15, duration: 0.4 }}
      className="bg-white/5 backdrop-blur-sm border border-white/8 rounded-2xl p-4 space-y-2"
    >
      <div className="flex items-center gap-3">
        {Icon && <Icon size={18} className="text-glow-purple opacity-80" />}
        <h4 className="text-sm font-semibold text-white/80">{title}</h4>
      </div>
      <p className="text-sm text-white/50 leading-relaxed">{text}</p>
    </motion.div>
  );
}
