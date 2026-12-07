import 'package:flutter/material.dart';

class MealPhoto extends StatelessWidget {
  const MealPhoto({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = Center(
      child: Icon(Icons.restaurant_outlined, color: colors.primary),
    );

    return ColoredBox(
      color: colors.surfaceContainerHigh,
      child: url.isEmpty
          ? placeholder
          : Image.network(
              url,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) => placeholder,
            ),
    );
  }
}
