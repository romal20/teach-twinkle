import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../controllers/teach_controller.dart';
import '../widgets/kiddo_button.dart';
import '../widgets/night_sky_background.dart';
import '../widgets/twinkle_widget.dart';

class InstructionScreen extends StatefulWidget {
  const InstructionScreen({super.key});

  @override
  State<InstructionScreen> createState() => _InstructionScreenState();
}

class _InstructionScreenState extends State<InstructionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut)
        .drive(Tween(begin: 0.0, end: 1.0));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NightSkyBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final hPad = w < 600 ? 20.0 : w < 900 ? 60.0 : 100.0;
                const maxW = 700.0;

                return Center(
                  child: SizedBox(
                    width: w < maxW ? w : maxW,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                          horizontal: hPad, vertical: 16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('🎮',
                                  style: TextStyle(fontSize: 36)),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6A1B9A),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text('How to Play',
                                    style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white)),
                              ),
                              const SizedBox(width: 12),
                              const Text('🎮',
                                  style: TextStyle(fontSize: 36)),
                            ],
                          ),
                          const SizedBox(height: 24),

                          _step('1', '🖼️', 'Look at the picture',
                              const Color(0xFFE3F2FD),
                              const Color(0xFF42A5F5)),
                          const SizedBox(height: 12),
                          _step('2', '👆', 'Tap the picture',
                              const Color(0xFFFFF8E1),
                              const Color(0xFFFFD740)),
                          const SizedBox(height: 12),
                          _step('3', '🔊', 'Listen to the sound',
                              const Color(0xFFE8F5E9),
                              const Color(0xFF66BB6A)),
                          const SizedBox(height: 12),
                          _step('4', '⭐', 'Earn a star for every match!',
                              const Color(0xFFFCE4EC),
                              const Color(0xFFEC407A)),
                          const SizedBox(height: 24),

                          // Twinkle preview
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(200),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withAlpha(20),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4))
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const TwinkleWidget(size: 70, glowLevel: 2),
                                const SizedBox(width: 16),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('Collect all 5 stars',
                                          style: TextStyle(
                                              fontFamily: 'Nunito',
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF5D4037))),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: List.generate(
                                          5,
                                          (_) => const Padding(
                                            padding:
                                                EdgeInsets.only(right: 4),
                                            child: Icon(Icons.star_rounded,
                                                color:
                                                    SproutColors.starFilled,
                                                size: 28),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          Consumer<TeachController>(
                            builder: (_, ctrl, __) => KiddoButton(
                              label: "Let's Go!",
                              emoji: '🌟',
                              color: const Color(0xFF66BB6A),
                              shadowColor: const Color(0xFF388E3C),
                              fontSize: 26,
                              horizontalPadding: 44,
                              verticalPadding: 18,
                              onTap: ctrl.onInstructionsContinue,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _step(String step, String emoji, String text,
      Color color, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
              color: borderColor.withAlpha(60),
              blurRadius: 8,
              offset: const Offset(0, 3))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration:
                BoxDecoration(color: borderColor, shape: BoxShape.circle),
            child: Center(
                child: Text(step,
                    style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white))),
          ),
          const SizedBox(width: 14),
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Flexible(
            child: Text(text,
                style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3E2723))),
          ),
        ],
      ),
    );
  }
}
