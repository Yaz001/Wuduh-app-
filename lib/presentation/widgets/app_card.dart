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
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border:
            border ??
            Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: .42),
            ),
        boxShadow: theme.brightness == Brightness.light
            ? [
                BoxShadow(
                  color: const Color(0xFF16343D).withValues(alpha: .045),
                  blurRadius: 13,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: content,
      ),
    );
  }
}
