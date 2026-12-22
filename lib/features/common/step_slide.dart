import 'package:flutter/material.dart';

/// Pages answered one after the other. Each new [step] slides in. Until it
/// has, taps do nothing, so a double tap can't answer the next one too.
class StepSlide extends StatefulWidget {
  const StepSlide({super.key, required this.step, required this.child});
  final int step;
  final Widget child;

  @override
  State<StepSlide> createState() => _StepSlideState();
}

class _StepSlideState extends State<StepSlide>
    with SingleTickerProviderStateMixin {
  late final _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );

  @override
  void didUpdateWidget(StepSlide old) {
    super.didUpdateWidget(old);
    if (old.step != widget.step) _slide.forward(from: 0);
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _slide,
    child: widget.child,
    builder: (context, child) => IgnorePointer(
      ignoring: _slide.value < 1,
      child: FractionalTranslation(
        translation: Offset(
          0.15 * (1 - Curves.easeOut.transform(_slide.value)),
          0,
        ),
        child: child,
      ),
    ),
  );
}
