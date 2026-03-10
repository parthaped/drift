import { motion } from "framer-motion";
import AnimatedOrb from "../components/AnimatedOrb";

export default function WelcomeScreen({ onNext }) {
  return (
    <div className="relative w-full h-full flex flex-col items-center justify-center px-8 text-center overflow-hidden">
      <AnimatedOrb />

      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.8, ease: "easeOut" }}
        className="relative z-10 flex flex-col items-center gap-6"
      >
        <h1 className="text-6xl font-bold tracking-tight bg-gradient-to-r from-white via-white/90 to-white/60 bg-clip-text text-transparent">
          Drift
        </h1>

        <p className="text-lg font-light text-white/60 tracking-wide">
          Feel who you are becoming.
        </p>

        <motion.p
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.4, duration: 0.8 }}
          className="text-sm text-white/35 max-w-[280px] leading-relaxed"
        >
          Drift reads the shape of your digital day to reveal whether your
          habits align with the person you want to become.
        </motion.p>

        <motion.button
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.7, duration: 0.5 }}
          whileTap={{ scale: 0.97 }}
          onClick={onNext}
          className="mt-8 px-10 py-3.5 rounded-2xl bg-white/10 backdrop-blur-sm border border-white/15 text-white font-medium text-base tracking-wide hover:bg-white/15 transition-all duration-300 shadow-lg shadow-glow-purple/10"
        >
          Begin
        </motion.button>
      </motion.div>
    </div>
  );
}
