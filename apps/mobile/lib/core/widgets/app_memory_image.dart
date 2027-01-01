import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../theme/app_spacing.dart';

/// A photo stored as base64 (memories). Decoded once per value, not on every
/// frame; a broken image shows a placeholder instead of nothing.
class AppMemoryImage extends StatefulWidget {
  const AppMemoryImage({
    super.key,
    required this.base64Data,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  final String base64Data;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  State<AppMemoryImage> createState() => _AppMemoryImageState();
}

class _AppMemoryImageState extends State<AppMemoryImage> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(covariant AppMemoryImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.base64Data != widget.base64Data) _decode();
  }

  void _decode() {
    try {
      _bytes = base64Decode(widget.base64Data);
    } on FormatException {
      _bytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes == null) return const _BrokenImage();
    // No fixed size: a tight parent (AspectRatio) makes it fill with [fit];
    // inside a scroll view or dialog it keeps the photo's own proportions.
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Image.memory(
        bytes,
        fit: widget.fit,
        gaplessPlayback: true,
        semanticLabel: widget.semanticLabel,
        errorBuilder: (_, _, _) => const _BrokenImage(),
      ),
    );
  }
}

class _BrokenImage extends StatelessWidget {
  const _BrokenImage();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Center(
        child: Icon(
          Iconsax.gallery_slash,
          color: scheme.onSurfaceVariant,
          size: AppSizes.iconLg,
        ),
      ),
    );
  }
}
