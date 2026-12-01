import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Decodes Base64 memory image data once per string change instead of on every build frame.
class MemoryImageView extends StatefulWidget {
  final String base64Data;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const MemoryImageView({
    super.key,
    required this.base64Data,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  State<MemoryImageView> createState() => _MemoryImageViewState();
}

class _MemoryImageViewState extends State<MemoryImageView> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(covariant MemoryImageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.base64Data != widget.base64Data) {
      _decode();
    }
  }

  void _decode() {
    try {
      _bytes = base64Decode(widget.base64Data);
    } catch (_) {
      _bytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_bytes == null) return const SizedBox.shrink();

    final image = Image.memory(
      _bytes!,
      height: widget.height,
      width: widget.width,
      fit: widget.fit,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );

    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: image,
      );
    }
    return image;
  }
}
