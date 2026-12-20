import 'package:flutter/material.dart';

class EditorialShimmer extends StatefulWidget {
  const EditorialShimmer({super.key, required this.caption});
  final String caption;

  @override
  State<EditorialShimmer> createState() => _EditorialShimmerState();
}

class _EditorialShimmerState extends State<EditorialShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surface;
    final highlight = Theme.of(context).colorScheme.secondary.withValues(
      alpha: .2,
    );
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(base, highlight, _controller.value, height: 300),
                const SizedBox(height: 18),
                Text(widget.caption),
                const SizedBox(height: 28),
                for (var i = 0; i < 5; i++) ...[
                  _bar(base, highlight, _controller.value, height: 22),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 28),
                _bar(base, highlight, _controller.value, height: 18),
                const SizedBox(height: 14),
                _bar(base, highlight, _controller.value, height: 18),
                const SizedBox(height: 14),
                _bar(base, highlight, _controller.value, height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(
    Color base,
    Color highlight,
    double opacity, {
    required double height,
  }) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Color.lerp(base, highlight, opacity),
        borderRadius: BorderRadius.circular(height > 100 ? 16 : 8),
      ),
    );
  }
}
