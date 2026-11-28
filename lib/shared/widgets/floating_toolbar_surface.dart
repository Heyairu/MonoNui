import "package:flutter/material.dart";

class FloatingToolbarSurface extends StatelessWidget {
  const FloatingToolbarSurface({
    super.key,
    required this.children,
    this.buttonSize = 48,
  });

  final List<Widget> children;
  final double buttonSize;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    elevation: 3,
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: Size.square(buttonSize),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
        ),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}
