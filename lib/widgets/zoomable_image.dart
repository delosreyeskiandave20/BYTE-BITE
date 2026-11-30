import 'package:flutter/material.dart';

import '../l10n/app_text.dart';

/// Wraps a thumbnail so tapping it opens the photo full screen, where it
/// can be pinched or double-tapped to zoom.
class ZoomableImage extends StatelessWidget {
  const ZoomableImage({
    required this.imageAsset,
    required this.title,
    required this.child,
    super.key,
  }) : image = null;

  /// Zooms any image, e.g. a seller's uploaded photo from the network.
  const ZoomableImage.provider({
    required ImageProvider this.image,
    required this.title,
    required this.child,
    super.key,
  }) : imageAsset = '';

  final String imageAsset;
  final ImageProvider? image;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Zoom photo of $title',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showImageProviderViewer(
          context,
          image ?? AssetImage(imageAsset),
          title,
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            child,
            Positioned(
              right: 6,
              bottom: 6,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.zoom_in,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen, zoomable view of a bundled photo.
Future<void> showImageViewer(
  BuildContext context,
  String imageAsset,
  String title,
) => showImageProviderViewer(context, AssetImage(imageAsset), title);

/// Full-screen, zoomable view of any image.
Future<void> showImageProviderViewer(
  BuildContext context,
  ImageProvider image,
  String title,
) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      pageBuilder: (_, _, _) => _ImageViewer(image: image, title: title),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class _ImageViewer extends StatefulWidget {
  const _ImageViewer({required this.image, required this.title});

  final ImageProvider image;
  final String title;

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> {
  final _controller = TransformationController();
  TapDownDetails? _doubleTap;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Double-tap toggles between fit and 2.5x around the tapped point.
  void _toggleZoom() {
    if (_controller.value.getMaxScaleOnAxis() > 1.01) {
      _controller.value = Matrix4.identity();
      return;
    }
    final point = _doubleTap?.localPosition ?? Offset.zero;
    const scale = 2.5;
    _controller.value = Matrix4.identity()
      ..translateByDouble(
        -point.dx * (scale - 1),
        -point.dy * (scale - 1),
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          tooltip: tr('Close zoomed image'),
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
      ),
      body: GestureDetector(
        onDoubleTapDown: (details) => _doubleTap = details,
        onDoubleTap: _toggleZoom,
        child: InteractiveViewer(
          transformationController: _controller,
          minScale: 1,
          maxScale: 5,
          child: SizedBox.expand(
            child: Image(
              image: widget.image,
              key: const ValueKey('zoomed-image'),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                  size: 48,
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: AppText(
            'Pinch or double-tap to zoom',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
      ),
    );
  }
}
