export default function AnimatedOrb({ variant = "default", score = 50 }) {
  const variants = {
    default: {
      colors: ["from-glow-purple", "via-glow-blue", "to-glow-teal"],
      size: "w-64 h-64",
    },
    result: {
      colors:
        score >= 70
          ? ["from-emerald-400", "via-teal-500", "to-cyan-400"]
          : score >= 40
            ? ["from-amber-400", "via-yellow-500", "to-orange-400"]
            : ["from-red-400", "via-pink-500", "to-rose-400"],
      size: "w-72 h-72",
    },
  };

  const v = variants[variant] || variants.default;

  return (
    <div className="absolute inset-0 flex items-center justify-center pointer-events-none overflow-hidden">
      {/* Primary orb */}
      <div
        className={`${v.size} rounded-full bg-gradient-to-br ${v.colors[0]} ${v.colors[1]} ${v.colors[2]} blur-3xl opacity-40`}
        style={{ animation: "float 8s ease-in-out infinite" }}
      />
      {/* Secondary orb */}
      <div
        className="absolute w-48 h-48 rounded-full bg-gradient-to-tr from-glow-pink via-glow-purple to-glow-blue blur-3xl opacity-20"
        style={{ animation: "float 12s ease-in-out infinite reverse" }}
      />
      {/* Tertiary accent */}
      <div
        className="absolute w-32 h-32 rounded-full bg-gradient-to-bl from-glow-teal to-glow-blue blur-2xl opacity-25"
        style={{ animation: "float 10s ease-in-out infinite 2s" }}
      />
    </div>
  );
}
