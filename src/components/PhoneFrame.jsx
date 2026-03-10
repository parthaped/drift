export default function PhoneFrame({ children }) {
  return (
    <div className="w-full h-full md:w-[390px] md:h-[844px] md:rounded-[3rem] md:border md:border-white/10 md:shadow-2xl md:shadow-black/50 relative overflow-hidden bg-drift-900">
      {/* Dynamic Island */}
      <div className="hidden md:flex absolute top-2.5 left-1/2 -translate-x-1/2 w-[126px] h-[36px] bg-black rounded-full z-50 items-center justify-center">
        <div className="w-3 h-3 rounded-full bg-drift-800 border border-white/5" />
      </div>
      {/* Screen content */}
      <div className="w-full h-full overflow-hidden relative">
        {children}
      </div>
      {/* Home indicator */}
      <div className="hidden md:block absolute bottom-2 left-1/2 -translate-x-1/2 w-32 h-1 bg-white/20 rounded-full z-50" />
    </div>
  );
}
