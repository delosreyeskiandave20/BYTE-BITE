import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Skeleton loading: grey placeholder shapes in the layout of the content
/// that is on its way, with a soft light sweep across them. Used in place of
/// spinners wherever a page waits for its data.
class Shimmer extends StatefulWidget {
  const Shimmer({required this.child, super.key});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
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
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) {
            final shift = _controller.value * 3 - 1.5;
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment(shift - 1, -0.3),
                end: Alignment(shift + 1, 0.3),
                colors: const [
                  _SkeletonColors.base,
                  _SkeletonColors.highlight,
                  _SkeletonColors.base,
                ],
                stops: const [0.35, 0.5, 0.65],
              ).createShader(bounds),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

abstract final class _SkeletonColors {
  static const base = Color(0xFFE9E5DD);
  static const highlight = Color(0xFFF7F4EE);
}

/// One placeholder shape. Place it inside a [Shimmer].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    this.width,
    this.height = 12,
    this.radius = 8,
    this.circle = false,
    super.key,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: _SkeletonColors.base,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// A list of cards, each with a picture (square or round) and two text lines.
/// Matches the shop list and chat inbox rows.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    this.count = 6,
    this.leadingSize = 78,
    this.roundLeading = false,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
    this.card = true,
    super.key,
  });

  final int count;
  final double leadingSize;
  final bool roundLeading;
  final EdgeInsets padding;
  final bool card;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        itemCount: count,
        separatorBuilder: (_, _) => SizedBox(height: card ? 12 : 4),
        itemBuilder: (context, index) {
          final row = Row(
            children: [
              SkeletonBox(
                width: leadingSize,
                height: leadingSize,
                radius: 14,
                circle: roundLeading,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FractionallySizedBox(
                      widthFactor: index.isEven ? 0.7 : 0.55,
                      child: const SkeletonBox(height: 15),
                    ),
                    const SizedBox(height: 9),
                    FractionallySizedBox(
                      widthFactor: index.isEven ? 0.9 : 0.75,
                      child: const SkeletonBox(height: 11),
                    ),
                  ],
                ),
              ),
            ],
          );
          if (!card) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: row,
            );
          }
          return Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: row,
          );
        },
      ),
    );
  }
}

/// Text-only rows, like a plain list of names.
class SkeletonLines extends StatelessWidget {
  const SkeletonLines({this.count = 10, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    const widths = [0.25, 0.6, 0.5, 0.7, 0.45, 0.65];
    return Shimmer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        itemCount: count,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: widths[index % widths.length],
              child: SkeletonBox(height: index % 4 == 0 ? 10 : 14),
            ),
          ),
        ),
      ),
    );
  }
}

/// One item card for a two-column grid: picture, name, price.
class SkeletonItemCard extends StatelessWidget {
  const SkeletonItemCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: SkeletonBox(height: double.infinity, radius: 12)),
          SizedBox(height: 10),
          SkeletonBox(height: 13),
          SizedBox(height: 7),
          FractionallySizedBox(
            widthFactor: 0.5,
            child: SkeletonBox(height: 13),
          ),
        ],
      ),
    );
  }
}

/// A shop page on its way: banner, name, then a grid of item cards.
class SkeletonShopPage extends StatelessWidget {
  const SkeletonShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          const SkeletonBox(height: 220, radius: 0),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.6,
                  child: SkeletonBox(height: 20),
                ),
                SizedBox(height: 10),
                FractionallySizedBox(
                  widthFactor: 0.8,
                  child: SkeletonBox(height: 12),
                ),
              ],
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.72,
            children: [for (var i = 0; i < 4; i++) const SkeletonItemCard()],
          ),
        ],
      ),
    );
  }
}

/// A chat on its way: message bubbles on both sides.
class SkeletonChat extends StatelessWidget {
  const SkeletonChat({super.key});

  @override
  Widget build(BuildContext context) {
    const bubbles = [
      (false, 0.62, 44.0),
      (true, 0.5, 36.0),
      (false, 0.7, 58.0),
      (true, 0.42, 36.0),
      (false, 0.55, 44.0),
      (true, 0.65, 52.0),
    ];
    return Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          for (final (mine, width, height) in bubbles)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Align(
                alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: width,
                  child: SkeletonBox(height: height, radius: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The parts catalog on its way: heading, brand tiles, then a picture card.
class SkeletonCatalog extends StatelessWidget {
  const SkeletonCatalog({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.55,
            child: SkeletonBox(height: 22),
          ),
          const SizedBox(height: 10),
          const FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.8,
            child: SkeletonBox(height: 12),
          ),
          const SizedBox(height: 20),
          for (var row = 0; row < 2; row++) ...[
            Row(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  const Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: SkeletonBox(height: double.infinity, radius: 14),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
          const AspectRatio(
            aspectRatio: 4 / 3,
            child: SkeletonBox(height: double.infinity, radius: 18),
          ),
        ],
      ),
    );
  }
}

/// Shop results inside the search page: two compact item rows.
class SkeletonResultRows extends StatelessWidget {
  const SkeletonResultRows({this.count = 2, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              children: [
                const SkeletonBox(width: 56, height: 56, radius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FractionallySizedBox(
                        widthFactor: i.isEven ? 0.7 : 0.55,
                        child: const SkeletonBox(height: 14),
                      ),
                      const SizedBox(height: 8),
                      const FractionallySizedBox(
                        widthFactor: 0.35,
                        child: SkeletonBox(height: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The owner dashboard on its way: shop card, then a few item rows.
class SkeletonDashboard extends StatelessWidget {
  const SkeletonDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: const [
          SkeletonBox(height: 150, radius: 18),
          SizedBox(height: 16),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.5,
            child: SkeletonBox(height: 18),
          ),
          SizedBox(height: 14),
          SkeletonBox(height: 48, radius: 14),
          SizedBox(height: 10),
          SkeletonBox(height: 48, radius: 14),
          SizedBox(height: 20),
          SkeletonResultRows(count: 3),
        ],
      ),
    );
  }
}
