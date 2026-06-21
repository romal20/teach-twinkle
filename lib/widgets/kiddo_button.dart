import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Large, chunky, preschool-friendly button with a 3D pressed effect.
class KiddoButton extends StatefulWidget {
  final String label;
  final String? emoji;
  final VoidCallback onTap;
  final Color color;
  final Color shadowColor;
  final double fontSize;
  final double horizontalPadding;
  final double verticalPadding;

  const KiddoButton({
    super.key,
    required this.label,
    required this.onTap,
    this.emoji,
    this.color = SproutColors.buttonPrimary,
    this.shadowColor = const Color(0xFFBF360C),
    this.fontSize = 26,
    this.horizontalPadding = 40,
    this.verticalPadding = 18,
  });

  @override
  State<KiddoButton> createState() => _KiddoButttonState();
}

class _KiddoButttonState extends State<KiddoButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _scaleCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        _scaleCtrl.forward();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        _scaleCtrl.reverse();
        widget.onTap();
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        _scaleCtrl.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnim.value,
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          padding: EdgeInsets.symmetric(
            horizontal: widget.horizontalPadding,
            vertical: widget.verticalPadding,
          ),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(50),
            boxShadow: _pressed
                ? []
                : [
                    BoxShadow(
                      color: widget.shadowColor,
                      offset: const Offset(0, 5),
                      blurRadius: 0,
                    ),
                    BoxShadow(
                      color: widget.shadowColor.withAlpha(80),
                      offset: const Offset(0, 8),
                      blurRadius: 12,
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.emoji != null) ...[
                Text(widget.emoji!, style: TextStyle(fontSize: widget.fontSize)),
                const SizedBox(width: 10),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.8,
                  shadows: const [
                    Shadow(
                      color: Color(0x55000000),
                      offset: Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
