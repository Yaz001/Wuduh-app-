import 'package:flutter/material.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(15),
    this.onTap,
    this.color,
    this.border,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(20);
    final decoration = BoxDecoration(
      color: color ?? theme.colorScheme.surface,
      borderRadius: radius,
      border:
          border ??
          Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: .42),
          ),
      boxShadow: theme.brightness == Brightness.light
          ? [
              BoxShadow(
                color: const Color(0xFF16343D).withValues(alpha: .035),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ]
          : null,
    );
    if (onTap == null)
      return Container(padding: padding, decoration: decoration, child: child);
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: decoration,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            hoverColor: theme.colorScheme.primary.withValues(alpha: .04),
            focusColor: theme.colorScheme.primary.withValues(alpha: .1),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
