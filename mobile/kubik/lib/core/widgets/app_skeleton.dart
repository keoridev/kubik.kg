import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Reusable Shimmer container that animates a soft gradient sweep across its children.
class Shimmer extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Color highlightColor;
  final Duration duration;

  const Shimmer({
    super.key,
    required this.child,
    this.baseColor = const Color(0xFFE2E8F0),
    this.highlightColor = const Color(0xFFF8FAFC),
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
              colors: [
                widget.baseColor,
                widget.baseColor,
                widget.highlightColor,
                widget.baseColor,
                widget.baseColor,
              ],
              transform: _SlidingGradientTransform(slidePercent: _controller.value),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (slidePercent * 2 - 1), 0.0, 0.0);
  }
}

/// Generic skeleton rectangle box with rounded corners.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;
  final Color? color;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 8,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Skeleton for a Destination Hub card (2x2 grid item)
class HubCardSkeleton extends StatelessWidget {
  const HubCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(12),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 40, height: 40, borderRadius: 12),
              SkeletonBox(width: 16, height: 16, borderRadius: 4),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 90, height: 14, borderRadius: 6),
              SizedBox(height: 6),
              SkeletonBox(width: 65, height: 11, borderRadius: 4),
            ],
          ),
          SkeletonBox(width: double.infinity, height: 22, borderRadius: 8),
        ],
      ),
    );
  }
}

/// Skeleton for a Batch Trip card
class TripCardSkeleton extends StatelessWidget {
  const TripCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Departure time + occupied slots
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 100, height: 28, borderRadius: 10),
              SkeletonBox(width: 120, height: 24, borderRadius: 10),
            ],
          ),
          const SizedBox(height: 14),

          // Origin Corridor & Destination
          const Row(
            children: [
              SkeletonBox(width: 16, height: 16, borderRadius: 8),
              SizedBox(width: 8),
              Expanded(
                child: SkeletonBox(height: 15, borderRadius: 6),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              SkeletonBox(width: 16, height: 16, borderRadius: 8),
              SizedBox(width: 8),
              Expanded(
                child: SkeletonBox(height: 15, borderRadius: 6),
              ),
            ],
          ),
          const SizedBox(height: 14),

          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 12),

          // Driver & Porter Schematic slots
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  SkeletonBox(width: 32, height: 32, borderRadius: 16),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 80, height: 13, borderRadius: 4),
                      SizedBox(height: 4),
                      SkeletonBox(width: 60, height: 10, borderRadius: 4),
                    ],
                  ),
                ],
              ),
              Row(
                children: List.generate(
                  6,
                  (index) => Container(
                    margin: const EdgeInsets.only(left: 4),
                    child: const SkeletonBox(width: 14, height: 18, borderRadius: 4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Price & Select Slot Button
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 50, height: 10, borderRadius: 4),
                  SizedBox(height: 4),
                  SkeletonBox(width: 80, height: 18, borderRadius: 6),
                ],
              ),
              SkeletonBox(width: 140, height: 42, borderRadius: 14),
            ],
          ),
        ],
      ),
    );
  }
}

/// Full screen skeleton representing HomeScreen during initial loading
class HomeScreenSkeletonView extends StatelessWidget {
  const HomeScreenSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notice banner skeleton
            const SkeletonBox(width: double.infinity, height: 52, borderRadius: 16),
            const SizedBox(height: 18),

            // Section title skeleton
            const SkeletonBox(width: 160, height: 20, borderRadius: 6),
            const SizedBox(height: 6),
            const SkeletonBox(width: 220, height: 12, borderRadius: 4),
            const SizedBox(height: 12),

            // 4 Hubs Grid Skeleton
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.05,
              children: const [
                HubCardSkeleton(),
                HubCardSkeleton(),
                HubCardSkeleton(),
                HubCardSkeleton(),
              ],
            ),
            const SizedBox(height: 22),

            // Section title skeleton
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 180, height: 20, borderRadius: 6),
                SkeletonBox(width: 70, height: 14, borderRadius: 6),
              ],
            ),
            const SizedBox(height: 12),

            // 2 Trip cards skeleton
            const TripCardSkeleton(),
            const TripCardSkeleton(),
          ],
        ),
      ),
    );
  }
}
