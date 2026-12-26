import 'dart:async';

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

class _BlinkingDotIndicatorState extends State<BlinkingDotIndicator> {
  // A timer, not an animation: a fade redraws the screen 60 times a second for
  // the whole game, which uses up the battery.
  late final Timer _timer = Timer.periodic(
    const Duration(milliseconds: 500),
    (_) => setState(() => _on = !_on),
  );
  var _on = true;

  @override
  void initState() {
    super.initState();
    _timer; // Start it.
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _on ? widget.color : widget.color.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      width: widget.size,
      height: widget.size,
    );
  }
}
