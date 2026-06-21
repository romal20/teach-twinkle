enum AppState {
  intro,        // Welcome / intro screen
  instructions, // How-to-play screen (shown once)
  teaching,     // Active gameplay
  sleeping,     // Idle timeout → sleep
  celebration,  // Per-round celebration (brief)
  completion,   // All 5 rounds done
  done,         // Post-completion (replay available)
}
