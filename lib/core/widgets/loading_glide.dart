import 'package:flutter/material.dart';

/// Indicateur de chargement linéaire « glide » du design system MI CASA :
/// une barre fine avec un segment qui glisse en boucle (1400 ms, ease-in-out).
class LoadingGlide extends StatefulWidget {
  const LoadingGlide({
    super.key,
    this.width = 128,
    this.height = 2,
    this.trackColor,
    this.segmentColor,
  });

  final double width;
  final double height;
  final Color? trackColor;
  final Color? segmentColor;

  @override
  State<LoadingGlide> createState() => _LoadingGlideState();
}

class _LoadingGlideState extends State<LoadingGlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final track = widget.trackColor ?? scheme.primary.withValues(alpha: 0.25);
    final segment = widget.segmentColor ?? scheme.onPrimary;

    return Semantics(
      label: 'Chargement en cours',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.height),
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: ColoredBox(
            color: track,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                // Segment de 1/3 de la piste, glissant de -1/3 à 1.
                final t = Curves.easeInOut.transform(_controller.value);
                return FractionallySizedBox(
                  alignment: Alignment(t * 2 - 1, 0),
                  widthFactor: 1 / 3,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: segment,
                      borderRadius: BorderRadius.circular(widget.height),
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
}
