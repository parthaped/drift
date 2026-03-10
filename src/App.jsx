import { useState, useCallback } from "react";
import { AnimatePresence, motion } from "framer-motion";
import PhoneFrame from "./components/PhoneFrame";
import DemoSwitcher from "./components/DemoSwitcher";
import WelcomeScreen from "./screens/WelcomeScreen";
import IdentityScreen from "./screens/IdentityScreen";
import SignalSyncScreen from "./screens/SignalSyncScreen";
import BehavioralSummaryScreen from "./screens/BehavioralSummaryScreen";
import ResultScreen from "./screens/ResultScreen";
import TrajectoryScreen from "./screens/TrajectoryScreen";
import HistoryScreen from "./screens/HistoryScreen";
import { getProfile } from "./data/mockBehaviorData";

const pageVariants = {
  enter: { opacity: 0, y: 24 },
  center: { opacity: 1, y: 0 },
  exit: { opacity: 0, y: -16 },
};

const pageTransition = {
  duration: 0.4,
  ease: [0.25, 0.1, 0.25, 1],
};

export default function App() {
  const [screen, setScreen] = useState("welcome");
  const [traits, setTraits] = useState([]);
  const [profileId, setProfileId] = useState("aligned");

  const profile = getProfile(profileId);
  const goTo = useCallback((s) => setScreen(s), []);

  const reset = useCallback(() => {
    setScreen("welcome");
    setTraits([]);
  }, []);

  const renderScreen = () => {
    switch (screen) {
      case "welcome":
        return <WelcomeScreen onNext={() => goTo("identity")} />;
      case "identity":
        return (
          <IdentityScreen
            onNext={() => goTo("sync")}
            traits={traits}
            setTraits={setTraits}
          />
        );
      case "sync":
        return <SignalSyncScreen onNext={() => goTo("summary")} />;
      case "summary":
        return (
          <BehavioralSummaryScreen
            onNext={() => goTo("result")}
            profile={profile}
          />
        );
      case "result":
        return (
          <ResultScreen
            onNext={() => goTo("trajectory")}
            traits={traits}
            profile={profile}
          />
        );
      case "trajectory":
        return (
          <TrajectoryScreen
            onNext={() => goTo("history")}
            onReset={reset}
            traits={traits}
            profile={profile}
          />
        );
      case "history":
        return <HistoryScreen onReset={reset} />;
      default:
        return null;
    }
  };

  return (
    <PhoneFrame>
      <DemoSwitcher profileId={profileId} setProfileId={setProfileId} />
      <AnimatePresence mode="wait">
        <motion.div
          key={screen}
          variants={pageVariants}
          initial="enter"
          animate="center"
          exit="exit"
          transition={pageTransition}
          className="absolute inset-0"
        >
          {renderScreen()}
        </motion.div>
      </AnimatePresence>
    </PhoneFrame>
  );
}
