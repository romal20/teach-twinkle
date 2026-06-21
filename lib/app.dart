import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'constants/colors.dart';
import 'controllers/teach_controller.dart';
import 'models/app_state.dart';
import 'screens/intro_screen.dart';
import 'screens/instruction_screen.dart';
import 'screens/game_screen.dart';
import 'screens/completion_screen.dart';

class SproutApp extends StatelessWidget {
  const SproutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Twinkle's Sound Match",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.dark(
          primary: SproutColors.sunYellow,
          secondary: SproutColors.accentCool,
          surface: SproutColors.backgroundBase,
        ),
        scaffoldBackgroundColor: SproutColors.backgroundBase,
        fontFamily: 'Nunito',
        useMaterial3: true,
      ),
      home: const _AppRouter(),
    );
  }
}

/// Top-level router that listens to [TeachController] and swaps screens
/// based on [AppState], using smooth animated page transitions.
class _AppRouter extends StatelessWidget {
  const _AppRouter();

  @override
  Widget build(BuildContext context) {
    return Consumer<TeachController>(
      builder: (context, controller, _) {
        final Widget screen = _resolveScreen(controller.appState);

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ),
              child: child,
            );
          },
          child: KeyedSubtree(
            key: ValueKey(controller.appState),
            child: screen,
          ),
        );
      },
    );
  }

  Widget _resolveScreen(AppState state) {
    switch (state) {
      case AppState.intro:
        return const IntroScreen();
      case AppState.instructions:
        return const InstructionScreen();
      case AppState.teaching:
      case AppState.sleeping:
        return const GameScreen();
      case AppState.completion:
      case AppState.done:
        return const CompletionScreen();
      // Legacy states — map to reasonable screens
      case AppState.celebration:
        return const GameScreen();
    }
  }
}
