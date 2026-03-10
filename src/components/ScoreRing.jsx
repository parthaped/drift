import { useEffect, useState } from "react";
import { motion } from "framer-motion";
import { getStatusColor } from "../lib/scoreAlignment";

export default function ScoreRing({ score, label }) {
  const [displayScore, setDisplayScore] = useState(0);
  const color = getStatusColor(score);

  const radius = 90;
  const circumference = 2 * Math.PI * radius;
  const progress = (displayScore / 100) * circumference;

  useEffect(() => {
    let current = 0;
    const step = Math.max(1, Math.floor(score / 60));
    const interval = setInterval(() => {
      current += step;
      if (current >= score) {
        current = score;
        clearInterval(interval);
      }
      setDisplayScore(current);
    }, 20);
    return () => clearInterval(interval);
  }, [score]);

  return (
    <motion.div
      initial={{ scale: 0.8, opacity: 0 }}
      animate={{ scale: 1, opacity: 1 }}
      transition={{ duration: 0.6, ease: "easeOut" }}
      className="relative flex items-center justify-center"
    >
      <div
        className="absolute w-56 h-56 rounded-full blur-3xl opacity-30"
        style={{ backgroundColor: color.main }}
      />

      <svg width="220" height="220" className="transform -rotate-90">
        <circle
          cx="110"
          cy="110"
          r={radius}
          fill="none"
          stroke="rgba(255,255,255,0.06)"
          strokeWidth="8"
        />
        <circle
          cx="110"
          cy="110"
          r={radius}
          fill="none"
          stroke={color.main}
          strokeWidth="8"
          strokeLinecap="round"
          strokeDasharray={circumference}
          strokeDashoffset={circumference - progress}
          style={{ transition: "stroke-dashoffset 0.05s linear" }}
        />
      </svg>

      <div className="absolute flex flex-col items-center">
        <span
          className="text-5xl font-bold tabular-nums"
          style={{ color: color.main }}
        >
          {displayScore}
        </span>
        <span
          className="text-lg font-medium mt-1 tracking-wide"
          style={{ color: color.main, opacity: 0.8 }}
        >
          {label}
        </span>
      </div>
    </motion.div>
  );
}
