import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/screening_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/soft_background.dart';
import '../widgets/soft_panel.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  String? _imagePath;
  Future<Size>? _imageSizeFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextPath = ModalRoute.of(context)!.settings.arguments as String;
    if (_imagePath == nextPath) return;

    _imagePath = nextPath;
    _imageSizeFuture = _loadImageSize(nextPath);
  }

  Future<Size> _loadImageSize(String imagePath) async {
    final bytes = await File(imagePath).readAsBytes();
    final decodedImage = await decodeImageFromList(bytes);
    return Size(decodedImage.width.toDouble(), decodedImage.height.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = _imagePath!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _CircleButton(
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    const _PreviewTag(
                      icon: Icons.photo_outlined,
                      label: 'Preview foto',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: FutureBuilder<Size>(
                    future: _imageSizeFuture,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primary,
                            backgroundColor: AppTheme.outline.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        );
                      }

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final imageSize = snapshot.data!;
                          final cardSize = _containedPreviewSize(
                            constraints,
                            imageSize.width / imageSize.height,
                          );

                          return Center(
                            child: Container(
                              width: cardSize.width,
                              height: cardSize.height,
                              decoration: BoxDecoration(
                                color: const Color(0xFF121016),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.10),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.22),
                                    blurRadius: 28,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InteractiveViewer(
                                minScale: 1,
                                maxScale: 4,
                                child: Image.file(
                                  File(imagePath),
                                  fit: BoxFit.fill,
                                  width: cardSize.width,
                                  height: cardSize.height,
                                  errorBuilder: (_, __, ___) => Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.broken_image_outlined,
                                          size: 68,
                                          color: Colors.white.withValues(
                                            alpha: 0.32,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Gagal memuat gambar',
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                                color: Colors.white70,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                SoftPanel(
                  padding: const EdgeInsets.all(18),
                  borderRadius: BorderRadius.circular(28),
                  colors: [
                    Colors.white.withValues(alpha: 0.95),
                    const Color(0xFFF9FAFB),
                  ],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Pastikan foto siap dianalisis',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Konjungtiva terlihat jelas, tidak blur, dan pencahayaan cukup sebelum masuk ke crop.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _PreviewTag(
                            icon: Icons.visibility_outlined,
                            label: 'Area terlihat',
                          ),
                          _PreviewTag(
                            icon: Icons.filter_tilt_shift,
                            label: 'Fokus cukup',
                          ),
                          _PreviewTag(
                            icon: Icons.wb_sunny_outlined,
                            label: 'Cahaya merata',
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Ulang',
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(54),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GradientActionButton(
                              minHeight: 54,
                              onPressed: () {
                                context.read<ScreeningProvider>().setImage(
                                  imagePath,
                                );
                                Navigator.pushNamed(context, '/crop');
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_rounded),
                                  SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Gunakan foto',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Size _containedPreviewSize(BoxConstraints constraints, double imageAspect) {
    final maxWidth = constraints.maxWidth;
    final maxHeight = constraints.maxHeight;

    var width = maxWidth;
    var height = width / imageAspect;

    if (height > maxHeight) {
      height = maxHeight;
      width = height * imageAspect;
    }

    return Size(width, height);
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.78),
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
      ),
    );
  }
}

class _PreviewTag extends StatelessWidget {
  const _PreviewTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.outline.withValues(alpha: 0.78)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppTheme.success),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
