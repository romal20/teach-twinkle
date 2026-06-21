import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../controllers/teach_controller.dart';
import '../widgets/kiddo_button.dart';
import '../widgets/night_sky_background.dart';
import '../widgets/twinkle_widget.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entryCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut)
        .drive(Tween(begin: 0.0, end: 1.0));
    _slideAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut)
        .drive(Tween(begin: const Offset(0, 0.06), end: Offset.zero));
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NightSkyBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final isDesktop = w >= 900;
                  final hPad = w < 600 ? 24.0 : 40.0;
                  final twinkleSize =
                      w < 600 ? 150.0 : w < 900 ? 190.0 : 220.0;

                  // return Center(
                  //   child: SizedBox(
                  //     width: w < 700 ? w : 700,
                  //     child: SingleChildScrollView(
                  //     padding: EdgeInsets.symmetric(
                  //         horizontal: hPad, vertical: 20),
                  //     child: Column(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         // Twinkle
                  //         TwinkleWidget(glowLevel: 0, size: twinkleSize),
                  //         const SizedBox(height: 20),

                  //         // Title card
                  //         Container(
                  //           padding: const EdgeInsets.symmetric(
                  //               horizontal: 28, vertical: 18),
                  //           decoration: BoxDecoration(
                  //             color: Colors.white.withAlpha(20),
                  //             borderRadius: BorderRadius.circular(28),
                  //             border: Border.all(
                  //               color: const Color(0xFFFFF9C4)
                  //                   .withAlpha(80),
                  //               width: 2,
                  //             ),
                  //           ),
                  //           child: const Column(
                  //             children: [
                  //               Text(
                  //                 'Teach Twinkle',
                  //                 textAlign: TextAlign.center,
                  //                 style: TextStyle(
                  //                   fontFamily: 'Nunito',
                  //                   fontSize: 38,
                  //                   fontWeight: FontWeight.w800,
                  //                   color: Color(0xFFFFD54F),
                  //                 ),
                  //               ),
                  //               SizedBox(height: 6),
                  //               Text(
                  //                 'A tiny star fell from the sky.\n'
                  //                 'Help Twinkle learn about Earth!',
                  //                 textAlign: TextAlign.center,
                  //                 style: TextStyle(
                  //                   fontFamily: 'Nunito',
                  //                   fontSize: 17,
                  //                   fontWeight: FontWeight.w600,
                  //                   color: Color(0xFFE3F2FD),
                  //                   height: 1.5,
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //         const SizedBox(height: 28),

                  //         // Floating stars
                  //         const _FloatingStarRow(),
                  //         const SizedBox(height: 32),

                  //         // Start button
                  //         Consumer<TeachController>(
                  //           builder: (_, ctrl, __) => KiddoButton(
                  //             label: 'Start Teaching!',
                  //             emoji: '⭐',
                  //             color: const Color(0xFFFF7043),
                  //             shadowColor: const Color(0xFFBF360C),
                  //             fontSize: 24,
                  //             horizontalPadding: 40,
                  //             verticalPadding: 18,
                  //             onTap: ctrl.onStartTapped,
                  //           ),
                  //         ),
                  //         const SizedBox(height: 20),
                  //       ],
                  //     ),
                  //   ),
                  //   ),  // SizedBox maxW
                  // );
                  return Padding(
  padding: EdgeInsets.symmetric(
    horizontal: isDesktop ? 48 : hPad,
    vertical: 20,
  ),
  child: isDesktop
      ? Row(
          children: [
            Expanded(
              flex: 5,
              child: Center(
                child: TwinkleWidget(
                  glowLevel: 0,
                  size: twinkleSize + 40,
                ),
              ),
            ),

            Expanded(
              flex: 5,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 500,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 24,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(20),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: const Color(0xFFFFF9C4)
                                .withAlpha(80),
                            width: 2,
                          ),
                        ),
                        child: const Column(
                          children: [
                            Text(
                              'Teach Twinkle',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 44,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFFFD54F),
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'A tiny star fell from the sky.\n'
                              'Help Twinkle learn about Earth!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFE3F2FD),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      const _FloatingStarRow(),

                      const SizedBox(height: 32),

                      Consumer<TeachController>(
                        builder: (_, ctrl, __) => KiddoButton(
                          label: 'Start Teaching!',
                          emoji: '⭐',
                          color: const Color(0xFFFF7043),
                          shadowColor: const Color(0xFFBF360C),
                          fontSize: 24,
                          horizontalPadding: 40,
                          verticalPadding: 18,
                          onTap: ctrl.onStartTapped,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        )
      : SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: hPad,
            vertical: 20,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TwinkleWidget(
                glowLevel: 0,
                size: twinkleSize,
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(20),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: const Color(0xFFFFF9C4)
                        .withAlpha(80),
                    width: 2,
                  ),
                ),
                child: const Column(
                  children: [
                    Text(
                      'Teach Twinkle',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFFD54F),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'A tiny star fell from the sky.\n'
                      'Help Twinkle learn about Earth!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE3F2FD),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const _FloatingStarRow(),

              const SizedBox(height: 32),

              Consumer<TeachController>(
                builder: (_, ctrl, __) => KiddoButton(
                  label: 'Start Teaching!',
                  emoji: '⭐',
                  color: const Color(0xFFFF7043),
                  shadowColor: const Color(0xFFBF360C),
                  fontSize: 24,
                  horizontalPadding: 40,
                  verticalPadding: 18,
                  onTap: ctrl.onStartTapped,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _FloatingStarRow extends StatefulWidget {
  const _FloatingStarRow();

  @override
  State<_FloatingStarRow> createState() => _FloatingStarRowState();
}

class _FloatingStarRowState extends State<_FloatingStarRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (i) {
            final offset = (i * 0.2 + _ctrl.value) % 1.0;
            final dy =
                -10.0 * (1.0 - (offset - 0.5).abs() * 2).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Transform.translate(
                offset: Offset(0, dy),
                child: const Icon(Icons.star_rounded,
                    color: SproutColors.starFilled, size: 34),
              ),
            );
          }),
        );
      },
    );
  }
}
