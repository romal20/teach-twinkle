import 'package:flutter/material.dart';
import '../models/teach_object.dart';

/// Large vocabulary card for ages 3–5.
///
/// Structure (top → bottom inside card):
///   Large image/emoji (fills most of card)
///   Large bold word label (inside card, prominent)
///
/// No floating label. Word is one of the largest elements on screen.
/// Proportions designed for small hands and large tap targets.
class ObjectCard extends StatefulWidget {
  final TeachObject object;
  final VoidCallback onTapped;
  final bool tapped;
  final bool enabled;

  const ObjectCard({
    super.key,
    required this.object,
    required this.onTapped,
    this.tapped = false,
    this.enabled = true,
  });

  @override
  State<ObjectCard> createState() => ObjectCardState();
}

class ObjectCardState extends State<ObjectCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _entryCtrl;
  late Animation<double> _entryScale;
  late Animation<double> _entryFade;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _entryScale = CurvedAnimation(
            parent: _entryCtrl, curve: Curves.elasticOut)
        .drive(Tween(begin: 0.75, end: 1.0));
    _entryFade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut)
        .drive(Tween(begin: 0.0, end: 1.0));

    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 260));
    _pulseScale = TweenSequence<double>([
  TweenSequenceItem(
    tween: Tween(begin: 1.0, end: 1.04),
    weight: 50,
  ),
  TweenSequenceItem(
    tween: Tween(begin: 1.04, end: 1.0),
    weight: 50,
  ),
]).animate(
  CurvedAnimation(
    parent: _pulseCtrl,
    curve: Curves.easeInOut,
  ),
);

    _entryCtrl.forward();
  }

  void animateIn() => _entryCtrl.forward(from: 0);

  @override
  void didUpdateWidget(ObjectCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tapped && !oldWidget.tapped) {
      _pulseCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_entryCtrl, _pulseCtrl]),
      builder: (_, child) => FadeTransition(
        opacity: _entryFade,
        child: Transform.scale(
          scale: _entryScale.value * _pulseScale.value,
          child: child,
        ),
      ),
      child: GestureDetector(
        onTap: widget.enabled ? widget.onTapped : null,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final hasImage = widget.object.assetPath.isNotEmpty;

            // Image takes ~58% of card width
            final imgSize = (w * 0.58).clamp(90.0, 220.0);
            // Emoji size for objects without images
            final emojiSize = (w * 0.44).clamp(72.0, 160.0);
            // Word label is BIG — the vocabulary is the point
            final wordSize = (w * 0.13).clamp(26.0, 48.0);

            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.06,
                vertical: w * 0.07,
              ),
              // decoration: BoxDecoration(
              //   // Warm white card, subtle tint per object category
              //   color: widget.object.cardColor,
              //   borderRadius: BorderRadius.circular(32),
              //   border: Border.all(
              //     color: widget.tapped
              //         ? const Color(0xFF00E676) // bright green glow on tap
              //         : Colors.white.withAlpha(180),
              //     width: widget.tapped ? 4.0 : 2.5,
              //   ),
              //   boxShadow: [
              //     BoxShadow(
              //       color: widget.tapped
              //           ? const Color(0xFF00E676).withAlpha(120)
              //           : Colors.black.withAlpha(40),
              //       blurRadius: widget.tapped ? 28 : 16,
              //       spreadRadius: widget.tapped ? 4 : 0,
              //       offset: const Offset(0, 6),
              //     ),
              //   ],
              // ),
              decoration: BoxDecoration(
  color: widget.object.cardColor,
  borderRadius: BorderRadius.circular(32),

  border: Border.all(
    color: widget.tapped
        ? const Color(0xFFFFD54F)
        : Colors.white.withAlpha(180),
    width: widget.tapped ? 4.0 : 2.5,
  ),

  boxShadow: [
    BoxShadow(
      color: widget.tapped
          ? const Color(0x66FFD54F)
          : Colors.black.withAlpha(40),
      blurRadius: widget.tapped ? 36 : 16,
      spreadRadius: widget.tapped ? 6 : 0,
      offset: const Offset(0, 6),
    ),

    if (widget.tapped)
      const BoxShadow(
        color: Color(0x33FFF59D),
        blurRadius: 60,
        spreadRadius: 10,
      ),
  ],
),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Visual (image or emoji) ──────────────────────────
                  if (hasImage)
                    SizedBox(
                      width: imgSize,
                      height: imgSize,
                      child: Image.asset(
                        widget.object.assetPath,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Text(
                          widget.object.emoji,
                          style: TextStyle(fontSize: emojiSize),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    Text(
                      widget.object.emoji,
                      style: TextStyle(fontSize: emojiSize),
                      textAlign: TextAlign.center,
                    ),

                  SizedBox(height: w * 0.05),

                  // ── Vocabulary word — LARGE, inside card ─────────────
                  Text(
                    widget.object.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: wordSize,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1A237E), // deep navy — high contrast
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
