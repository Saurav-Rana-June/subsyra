import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/buttons/custom.outlined.button.dart';
import 'package:subsyra/presentation/widgets/buttons/custom.primary.button.dart';
import 'package:subsyra/presentation/widgets/buttons/custom.text.button.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';

/// Interactive square/rounded-avatar image crop modal built purely in Flutter.
///
/// Supports pan/drag positioning, mouse-wheel/pinch zoom, zoom slider controls,
/// grid framing guides, a "Use original" bypass, and high-DPI PNG export.
class CustomImageCropModal extends StatefulWidget {
  const CustomImageCropModal({
    super.key,
    required this.imageBytes,
    this.title = 'Crop profile photo',
    this.subtitle = 'Drag to reposition and zoom to frame your avatar.',
    this.confirmText = 'Crop & save',
    this.allowOriginal = true,
  });

  /// Raw bytes of the image selected from the user's device.
  final Uint8List imageBytes;

  /// Dialog header title.
  final String title;

  /// Helper subtitle beneath [title].
  final String subtitle;

  /// Primary confirm CTA text.
  final String confirmText;

  /// Whether to show a "Use original" option alongside cropping.
  final bool allowOriginal;

  /// Presents the cropper dialog above the current route and returns cropped
  /// PNG bytes (or original bytes if chosen), or `null` if cancelled.
  static Future<Uint8List?> show(
    BuildContext context, {
    required Uint8List imageBytes,
    String title = 'Crop profile photo',
    String subtitle = 'Drag to reposition and zoom to frame your avatar.',
    String confirmText = 'Crop & save',
    bool allowOriginal = true,
  }) {
    return showDialog<Uint8List?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CustomImageCropModal(
        imageBytes: imageBytes,
        title: title,
        subtitle: subtitle,
        confirmText: confirmText,
        allowOriginal: allowOriginal,
      ),
    );
  }

  @override
  State<CustomImageCropModal> createState() => _CustomImageCropModalState();
}

class _CustomImageCropModalState extends State<CustomImageCropModal> {
  final GlobalKey _cropBoundaryKey = GlobalKey();
  final TransformationController _transformController =
      TransformationController();

  double _imageAspectRatio = 1.0;
  double _currentScale = 1.0;
  bool _isDecoding = true;
  bool _isExporting = false;
  bool _initializedTransform = false;
  String? _decodeError;

  @override
  void initState() {
    super.initState();
    _resolveImageDimensions();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  Future<void> _resolveImageDimensions() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.imageBytes);
      final frame = await codec.getNextFrame();
      final w = frame.image.width;
      final h = frame.image.height;
      frame.image.dispose();
      codec.dispose();
      if (!mounted) return;
      setState(() {
        _imageAspectRatio = (w > 0 && h > 0) ? w / h : 1.0;
        _isDecoding = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDecoding = false;
        _decodeError = 'Unable to decode selected image.';
      });
    }
  }

  (double, double) _computeChildSize(double cropSize) {
    if (_imageAspectRatio >= 1.0) {
      return (cropSize * _imageAspectRatio, cropSize);
    }
    return (cropSize, cropSize / _imageAspectRatio);
  }

  void _resetCrop(double cropSize) {
    final (childW, childH) = _computeChildSize(cropSize);
    final dx = -(childW - cropSize) / 2.0;
    final dy = -(childH - cropSize) / 2.0;
    _transformController.value = Matrix4.translationValues(dx, dy, 0.0);
    setState(() {
      _currentScale = 1.0;
      _initializedTransform = true;
    });
  }

  void _applyZoom(double newScale, double cropSize) {
    final clampedScale = newScale.clamp(1.0, 4.0);
    final matrix = _transformController.value.clone();
    final oldScale = matrix.getMaxScaleOnAxis();
    if (oldScale <= 0) return;

    final (childW, childH) = _computeChildSize(cropSize);
    final center = Offset(cropSize / 2.0, cropSize / 2.0);
    final oldTx = matrix.getTranslation().x;
    final oldTy = matrix.getTranslation().y;

    final focalContentX = (center.dx - oldTx) / oldScale;
    final focalContentY = (center.dy - oldTy) / oldScale;

    var nextTx = center.dx - focalContentX * clampedScale;
    var nextTy = center.dy - focalContentY * clampedScale;

    final minTx = math.min(0.0, cropSize - childW * clampedScale);
    final minTy = math.min(0.0, cropSize - childH * clampedScale);
    nextTx = nextTx.clamp(minTx, 0.0);
    nextTy = nextTy.clamp(minTy, 0.0);

    _transformController.value = Matrix4.identity()
      ..translateByDouble(nextTx, nextTy, 0.0, 1.0)
      ..scaleByDouble(clampedScale, clampedScale, 1.0, 1.0);
    setState(() => _currentScale = clampedScale);
  }

  Future<void> _confirmCrop() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final renderObject = _cropBoundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        if (mounted) Navigator.of(context).pop(widget.imageBytes);
        return;
      }

      final ui.Image captured = await renderObject.toImage(pixelRatio: 2.0);
      final byteData = await captured.toByteData(
        format: ui.ImageByteFormat.png,
      );
      captured.dispose();

      if (!mounted) return;
      Navigator.of(context).pop(byteData?.buffer.asUint8List());
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isExporting = false;
        _decodeError = 'Failed to export cropped image.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenW = MediaQuery.of(context).size.width;
    final cropSize = math.min(280.0, math.max(180.0, screenW - 96.0));
    final (childW, childH) = _computeChildSize(cropSize);

    if (!_isDecoding && !_initializedTransform && _decodeError == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_initializedTransform) {
          _resetCrop(cropSize);
        }
      });
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: CustomPrimaryCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: AppTypography.h3.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 18),
                    tooltip: 'Cancel',
                    onPressed: _isExporting
                        ? null
                        : () => Navigator.of(context).pop(null),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Crop Viewport
              Center(
                child: _isDecoding
                    ? SizedBox.square(
                        dimension: cropSize,
                        child: Center(
                          child: Text(
                            'Loading image...',
                            style: AppTypography.r13.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                      )
                    : _decodeError != null
                    ? SizedBox.square(
                        dimension: cropSize,
                        child: Center(
                          child: Text(
                            _decodeError!,
                            textAlign: TextAlign.center,
                            style: AppTypography.r13.copyWith(
                              color: AppColors.dangerText,
                            ),
                          ),
                        ),
                      )
                    : SizedBox.square(
                        dimension: cropSize,
                        child: Stack(
                          children: [
                            RepaintBoundary(
                              key: _cropBoundaryKey,
                              child: ClipRect(
                                child: SizedBox.square(
                                  dimension: cropSize,
                                  child: InteractiveViewer(
                                    transformationController:
                                        _transformController,
                                    constrained: false,
                                    minScale: 1.0,
                                    maxScale: 4.0,
                                    onInteractionEnd: (_) {
                                      final scale = _transformController.value
                                          .getMaxScaleOnAxis()
                                          .clamp(1.0, 4.0);
                                      if ((scale - _currentScale).abs() >
                                          0.01) {
                                        setState(() => _currentScale = scale);
                                      }
                                    },
                                    child: SizedBox(
                                      width: childW,
                                      height: childH,
                                      child: Image.memory(
                                        widget.imageBytes,
                                        fit: BoxFit.fill,
                                        gaplessPlayback: true,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _CropGuidePainter(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 16),

              // Zoom Controls
              Row(
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.zoomOut, size: 16),
                    tooltip: 'Zoom out',
                    onPressed: _isDecoding || _decodeError != null
                        ? null
                        : () => _applyZoom(_currentScale - 0.25, cropSize),
                  ),
                  Expanded(
                    child: Slider(
                      value: _currentScale.clamp(1.0, 4.0),
                      min: 1.0,
                      max: 4.0,
                      onChanged: _isDecoding || _decodeError != null
                          ? null
                          : (val) => _applyZoom(val, cropSize),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.zoomIn, size: 16),
                    tooltip: 'Zoom in',
                    onPressed: _isDecoding || _decodeError != null
                        ? null
                        : () => _applyZoom(_currentScale + 0.25, cropSize),
                  ),
                  CustomTextButton(
                    text: 'Reset',
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    onPressed: _isDecoding || _decodeError != null
                        ? null
                        : () => _resetCrop(cropSize),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Footer Actions
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (widget.allowOriginal)
                    CustomTextButton(
                      text: 'Use original',
                      height: 40,
                      onPressed: _isExporting || _decodeError != null
                          ? null
                          : () => Navigator.of(context).pop(widget.imageBytes),
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomOutlinedButton(
                        text: 'Cancel',
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        onPressed: _isExporting
                            ? null
                            : () => Navigator.of(context).pop(null),
                      ),
                      const SizedBox(width: 10),
                      CustomPrimaryButton(
                        text: widget.confirmText,
                        isLoading: _isExporting,
                        backgroundColor: AppColors.primaryDark,
                        foregroundColor: AppColors.lightSurface,
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        onPressed: _isDecoding || _decodeError != null
                            ? null
                            : _confirmCrop,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CropGuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(24));

    // Dimmed corners outside the avatar rounded-square boundary
    final outsidePath = Path()
      ..addRect(rect)
      ..addRRect(rrect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      outsidePath,
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );

    // Subtle rule-of-thirds grid inside crop area
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 1.0;
    final thirdW = size.width / 3;
    final thirdH = size.height / 3;
    canvas.drawLine(Offset(thirdW, 0), Offset(thirdW, size.height), gridPaint);
    canvas.drawLine(
      Offset(thirdW * 2, 0),
      Offset(thirdW * 2, size.height),
      gridPaint,
    );
    canvas.drawLine(Offset(0, thirdH), Offset(size.width, thirdH), gridPaint);
    canvas.drawLine(
      Offset(0, thirdH * 2),
      Offset(size.width, thirdH * 2),
      gridPaint,
    );

    // Outer crop frame border
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

