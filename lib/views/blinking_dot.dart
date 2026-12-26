import 'package:material_ui/material_ui.dart';

class BlinkingDotIndicator extends StatefulWidget {
  const BlinkingDotIndicator({
    super.key,
    required this.size,
    required this.color,
  });
  final double size;
  final Color color;

  @override
  State<BlinkingDotIndicator> createState() => _BlinkingDotIndicatorState();
}

class _BlinkingDotIndicatorState extends State<BlinkingDotIndicator>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
        width: widget.size,
        height: widget.size,
      ),
    );
  }
}
