import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../theme/app_theme.dart';

class GameThumbnail extends StatelessWidget {
  const GameThumbnail({
    super.key,
    required this.imageUrl,
    this.height,
    this.borderRadius = 0,
    this.fit = BoxFit.cover,
  });

  final String imageUrl;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: imageUrl.isEmpty ? const _ThumbnailFallback() : _buildImage(),
      ),
    );
  }

  Widget _buildImage() {
    return Image.network(
      ApiConfig.imageUrl(imageUrl),
      fit: fit,
      height: height,
      width: double.infinity,
      gaplessPlayback: true,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _ThumbnailLoading();
      },
      errorBuilder: (context, error, stackTrace) => const _ThumbnailFallback(),
    );
  }
}

class _ThumbnailLoading extends StatelessWidget {
  const _ThumbnailLoading();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceHigh,
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _ThumbnailFallback extends StatelessWidget {
  const _ThumbnailFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceHigh,
      child: Center(
        child: Icon(Icons.videogame_asset_off_outlined, color: AppColors.textMuted, size: 28),
      ),
    );
  }
}
