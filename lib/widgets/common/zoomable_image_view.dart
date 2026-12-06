import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Opens a full-screen interactive zoomable image viewer for either memory bytes
/// or a network image URL.
Future<void> showFullScreenImageDialog({
  required BuildContext context,
  Uint8List? bytes,
  String? imageUrl,
  String? title,
}) async {
  final hasBytes = bytes != null;
  final hasUrl = imageUrl != null && imageUrl.isNotEmpty;
  if (!hasBytes && !hasUrl) return;

  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.88),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.5,
              child: hasBytes
                  ? Image.memory(bytes, fit: BoxFit.contain)
                  : Image.network(
                      imageUrl!,
                      fit: BoxFit.contain,
                      loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return const SizedBox(
                          width: 240,
                          height: 240,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          if (title != null && title.trim().isNotEmpty)
            PositionedDirectional(
              top: 8,
              start: 8,
              end: 52,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          PositionedDirectional(
            top: 4,
            end: 4,
            child: Material(
              color: Colors.black.withValues(alpha: 0.72),
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Reusable image container that displays a magnifying-glass "Tap to zoom image"
/// overlay pill and opens a full-screen [InteractiveViewer] on tap.
class ZoomableImageView extends StatelessWidget {
  final Uint8List? bytes;
  final String? imageUrl;
  final String tapToZoomLabel;
  final String? title;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double borderRadius;
  final bool showBorder;

  const ZoomableImageView({
    super.key,
    this.bytes,
    this.imageUrl,
    required this.tapToZoomLabel,
    this.title,
    this.height,
    this.width,
    this.fit = BoxFit.contain,
    this.borderRadius = AppRadius.md,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasBytes = bytes != null;
    final hasUrl = imageUrl != null && imageUrl!.isNotEmpty;
    if (!hasBytes && !hasUrl) return const SizedBox.shrink();

    final imgWidget = hasBytes
        ? Image.memory(
            bytes!,
            height: height,
            width: width,
            fit: fit,
          )
        : Image.network(
            imageUrl!,
            height: height,
            width: width,
            fit: fit,
            loadingBuilder: (_, child, progress) {
              if (progress == null) return child;
              return SizedBox(
                height: height ?? 160,
                width: width,
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
          );

    return GestureDetector(
      onTap: () => showFullScreenImageDialog(
        context: context,
        bytes: bytes,
        imageUrl: imageUrl,
        title: title,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          height: height,
          width: width,
          decoration: showBorder
              ? BoxDecoration(
                  color: AppColors.surface(isDark),
                  border: Border.all(color: AppColors.border(isDark)),
                  borderRadius: BorderRadius.circular(borderRadius),
                )
              : null,
          child: Stack(
            alignment: Alignment.center,
            fit: width == double.infinity ? StackFit.expand : StackFit.passthrough,
            children: [
              imgWidget,
              PositionedDirectional(
                bottom: 8,
                end: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.70),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.zoom_in_rounded,
                        size: 13.5,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        tapToZoomLabel,
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
