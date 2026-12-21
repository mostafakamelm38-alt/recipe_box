import 'package:flutter/material.dart';

import '../models/recipe.dart';

/// Shows the recipe image from the network, with a placeholder while it loads
/// and a fallback icon when the recipe has no image or the download fails.
class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.recipe,
    this.width,
    this.height,
    this.borderRadius = 12,
  });

  final Recipe recipe;
  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final Widget placeholder = Container(
      color: scheme.surface,
      child: Icon(Icons.restaurant_outlined, color: scheme.onSurfaceVariant),
    );

    Widget child;
    if (recipe.image.isEmpty) {
      child = placeholder;
    } else {
      child = Image.network(
        recipe.image,
        fit: BoxFit.cover,
        loadingBuilder: (
          BuildContext context,
          Widget child,
          ImageChunkEvent? progress,
        ) {
          if (progress == null) {
            return child;
          }
          return Container(
            color: scheme.surface,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) =>
            placeholder,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}
