import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/crop_selection.dart';
import '../providers/screening_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_widget.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/soft_background.dart';
import '../widgets/soft_panel.dart';

class CropScreen extends StatefulWidget {
  const CropScreen({super.key});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  bool _isProcessing = false;
  CropSelection? _currentCropSelection;
  Uint8List? _imageBytes;
  int _imageWidth = 0;
  int _imageHeight = 0;
  bool _imageLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final provider = context.read<ScreeningProvider>();
    final imagePath = provider.capturedImagePath;
    if (imagePath == null) return;

    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final decodedImage = await decodeImageFromList(bytes);
    if (!mounted) return;

    setState(() {
      _imageBytes = bytes;
      _imageWidth = decodedImage.width;
      _imageHeight = decodedImage.height;
      _imageLoaded = true;
    });
  }

  Future<void> _onConfirmCrop() async {
    if (_currentCropSelection == null) return;

    setState(() => _isProcessing = true);

    try {
      final provider = context.read<ScreeningProvider>();
      final selection = _currentCropSelection!;
      final rect = selection.bounds;
      await provider.cropAndPredict(
        rect.left.round(),
        rect.top.round(),
        rect.width.round(),
        rect.height.round(),
        topLeftEdgeX: selection.topLeftEdgeX,
        topLeftEdgeDepth: selection.topLeftEdgeDepth,
        topRightEdgeX: selection.topRightEdgeX,
        topRightEdgeDepth: selection.topRightEdgeDepth,
        topCurveDepth: selection.topCurveDepth,
        bottomLeftEdgeX: selection.bottomLeftEdgeX,
        bottomLeftEdgeDepth: selection.bottomLeftEdgeDepth,
        bottomRightEdgeX: selection.bottomRightEdgeX,
        bottomRightEdgeDepth: selection.bottomRightEdgeDepth,
        bottomCurveDepth: selection.bottomCurveDepth,
      );

      if (!mounted) return;

      if (provider.errorMessage != null) {
        _showErrorDialog(provider.errorMessage!);
      } else {
        Navigator.pushNamed(context, '/result');
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(e.toString());
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.error_outline_rounded, color: AppTheme.error),
            SizedBox(width: 10),
            Expanded(child: Text('Terjadi Kesalahan')),
          ],
        ),
        content: Text(message, style: const TextStyle(height: 1.45)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _onConfirmCrop();
            },
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accents = theme.extension<AppAccentColors>()!;

    if (!_imageLoaded || _imageBytes == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SoftBackground(
          child: Center(
            child: SoftPanel(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    color: AppTheme.primary,
                    backgroundColor: accents.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Menyiapkan editor crop',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF071013),
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      _TopCircleButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Pilih area konjungtiva',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const _CropBadge(label: 'Crop sabit'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _CropInstructionStrip(),
                  const SizedBox(height: 14),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final editorSize = _containedEditorSize(constraints);

                        return Center(
                          child: Container(
                            width: editorSize.width,
                            height: editorSize.height,
                            decoration: BoxDecoration(
                              color: const Color(0xFF13232E),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.10),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.34),
                                  blurRadius: 28,
                                  offset: const Offset(0, 16),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: CropWidget(
                              imageBytes: _imageBytes!,
                              imageWidth: _imageWidth,
                              imageHeight: _imageHeight,
                              fit: BoxFit.contain,
                              onCropChanged: (selection) {
                                _currentCropSelection = selection;
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  GradientActionButton(
                    onPressed: _isProcessing ? null : _onConfirmCrop,
                    minHeight: 58,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline_rounded),
                        SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Konfirmasi area',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isProcessing)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.48),
                child: Center(
                  child: SoftPanel(
                    margin: const EdgeInsets.symmetric(horizontal: 32),
                    colors: [
                      Colors.white.withValues(alpha: 0.96),
                      accents.rose.withValues(alpha: 0.32),
                    ],
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [accents.rose, accents.mint],
                            ),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(18),
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Menganalisis citra',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'AI sedang membaca warna konjungtiva. Mohon tunggu sebentar.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.62,
                            ),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Size _containedEditorSize(BoxConstraints constraints) {
    final maxWidth = constraints.maxWidth;
    final maxHeight = math.min(
      constraints.maxHeight,
      math.max(280.0, constraints.maxHeight * 0.72),
    );
    final imageAspect = _imageWidth / _imageHeight;

    var width = maxWidth;
    var height = width / imageAspect;

    if (height > maxHeight) {
      height = maxHeight;
      width = height * imageAspect;
    }

    return Size(width, height);
  }
}

class _TopCircleButton extends StatelessWidget {
  const _TopCircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.76),
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
      ),
    );
  }
}

class _CropBadge extends StatelessWidget {
  const _CropBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.crop_free_rounded, size: 17, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _CropInstructionStrip extends StatelessWidget {
  const _CropInstructionStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: const Row(
        children: [
          Icon(Icons.touch_app_rounded, size: 18, color: Colors.white),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tarik 4 titik merah sisi untuk garis miring/meruncing; sudut putih hanya ukuran area.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
