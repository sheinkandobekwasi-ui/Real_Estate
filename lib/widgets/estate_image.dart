import 'package:flutter/material.dart';

import '../theme/editorial_theme.dart';

/// Cross-platform estate image loader supporting bundled local assets on
/// both Flutter Web and Android (zero Firebase Storage dependency), with an
/// optional http/https fallback and a refined architectural placeholder.
class EstateImage extends StatelessWidget {
  const EstateImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
  });

  final String path;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) {
      return _ArchitecturalFallback(width: width, height: height);
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _ArchitecturalFallback(
            width: width,
            height: height,
            showProgress: true,
          );
        },
        errorBuilder: (context, error, stack) =>
            _ArchitecturalFallback(width: width, height: height),
      );
    }

    return Image.asset(
      trimmed,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: (context, error, stack) =>
          _ArchitecturalFallback(width: width, height: height),
    );
  }
}

class _ArchitecturalFallback extends StatelessWidget {
  const _ArchitecturalFallback({
    this.width,
    this.height,
    this.showProgress = false,
  });

  final double? width;
  final double? height;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            EditorialColors.charcoal,
            EditorialColors.slateWarm,
            EditorialColors.espresso,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: showProgress
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 1.6,
                color: EditorialColors.bronzeLight,
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.villa_outlined,
                  color: EditorialColors.bronze,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  'AURELIA ARCHIVE',
                  style: EditorialTheme.eyebrowStyle(
                    size: 9.5,
                    color: EditorialColors.sandMuted,
                  ),
                ),
              ],
            ),
    );
  }
}
