import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A premium frosted-glass card with soft shadows.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final LinearGradient? gradient;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadow;
  final double borderRadius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.gradient,
    this.onTap,
    this.shadow,
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedRadius = BorderRadius.circular(borderRadius);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin,
        decoration: BoxDecoration(
          borderRadius: resolvedRadius,
          boxShadow: shadow ?? AppShadows.soft,
        ),
        child: ClipRRect(
          borderRadius: resolvedRadius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: padding ?? const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: (color ?? const Color(0xFF1D2023)).withValues(
                  alpha: 0.4,
                ),
                borderRadius: resolvedRadius,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: gradient == null
                  ? child
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: resolvedRadius,
                      ),
                      child: child,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
