import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_radius.dart';

enum ImageVariant { avatar, square, rounded }

enum ImageType { asset, network, file }

class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.image,
    this.variant = ImageVariant.rounded,
    this.type = ImageType.network,
    this.width,
    this.height,
    this.padding,
    this.borderRadius,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.background = false,
    this.backgroundColor,
    this.errorBuilder,
    this.placeholder,
  });

  final String? image;
  final ImageVariant variant;
  final ImageType type;
  final double? width;
  final double? height;
  final double? padding;
  final BorderRadius? borderRadius;
  final BoxFit fit;
  final Alignment alignment;
  final bool background;
  final Color? backgroundColor;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;
  final Widget Function(BuildContext, String)? placeholder;

  BorderRadius? get _borderRadius {
    if (variant == ImageVariant.avatar) return null;

    return borderRadius ??
        BorderRadius.circular(
          variant == ImageVariant.rounded ? AppRadius.medium : 0,
        );
  }

  Widget _buildFallbackError(BuildContext context) {
    final size = width != null && width!.isFinite ? width! * 0.4 : 24.0;

    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        size: size,
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = image?.trim();
    final isAvatar = variant == ImageVariant.avatar;

    Widget child;

    if (imagePath == null || imagePath.isEmpty) {
      child =
          errorBuilder?.call(context, Exception('Empty image path'), null) ??
          _buildFallbackError(context);
    } else {
      child = switch (type) {
        ImageType.asset => Image.asset(
          imagePath,
          fit: fit,
          alignment: alignment,
          errorBuilder:
              errorBuilder ??
              (context, error, stackTrace) => _buildFallbackError(context),
        ),
        ImageType.network => CachedNetworkImage(
          imageUrl: imagePath,
          fit: fit,
          alignment: alignment,
          placeholder:
              placeholder ?? (context, url) => _buildPlaceholder(context),
          errorWidget: (context, url, error) =>
              errorBuilder?.call(context, error, null) ??
              _buildFallbackError(context),
        ),
        ImageType.file => Image.file(
          File(imagePath),
          fit: fit,
          alignment: alignment,
          errorBuilder:
              errorBuilder ??
              (context, error, stackTrace) => _buildFallbackError(context),
        ),
      };
    }

    return Container(
      width: width,
      height: height,
      padding: padding != null ? EdgeInsets.all(padding!) : null,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: background ? backgroundColor : Colors.transparent,
        shape: isAvatar ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isAvatar ? null : _borderRadius,
      ),
      child: child,
    );
  }
}
