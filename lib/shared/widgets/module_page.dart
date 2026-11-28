import 'package:flutter/material.dart';

class ModulePage extends StatelessWidget {
  const ModulePage({super.key, required this.child, this.center = false});

  final Widget child;
  final bool center;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final padding = constraints.maxWidth < 600 ? 16.0 : 24.0;
      return SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: center
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 2 * padding).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Center(child: child),
              )
            : child,
      );
    },
  );
}

class ModuleHeading extends StatelessWidget {
  const ModuleHeading({
    super.key,
    required this.icon,
    required this.title,
    this.small = false,
  });

  final IconData icon;
  final String title;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              title,
              style: small
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.titleLarge,
            ),
          ),
        ],
      ),
    );
  }
}
