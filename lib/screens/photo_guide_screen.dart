import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/soft_background.dart';
import '../widgets/soft_panel.dart';

class PhotoGuideScreen extends StatelessWidget {
  const PhotoGuideScreen({super.key});

  static const _ink = AppTheme.textPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                          const _GuideBadge(),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Panduan foto konjungtiva',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w800,
                          height: 1.12,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Pastikan bagian dalam kelopak mata bawah terlihat jelas sebelum mengambil foto.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textSecondary,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 22),
                      SoftPanel(
                        colors: const [Colors.white, Color(0xFFF9FAFB)],
                        padding: const EdgeInsets.all(20),
                        borderRadius: BorderRadius.circular(30),
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(26),
                              child: Container(
                                height: 210,
                                width: double.infinity,
                                color: Colors.white.withValues(alpha: 0.7),
                                child: Image.asset(
                                  'assets/images/panduan.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const _GuideItem(
                              icon: Icons.visibility_outlined,
                              title: 'Area yang difoto',
                              subtitle:
                                  'Konjungtiva palpebral pada kelopak mata bawah bagian dalam.',
                            ),
                            const SizedBox(height: 12),
                            const _GuideItem(
                              icon: Icons.wb_sunny_outlined,
                              title: 'Pencahayaan',
                              subtitle:
                                  'Gunakan cahaya merata, hindari bayangan dan pantulan kuat.',
                            ),
                            const SizedBox(height: 12),
                            const _GuideItem(
                              icon: Icons.center_focus_strong_outlined,
                              title: 'Stabilitas',
                              subtitle:
                                  'Posisikan area merah muda di tengah frame dan tahan 1-2 detik.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      SoftPanel(
                        colors: [
                          Colors.white.withValues(alpha: 0.96),
                          const Color(0xFFFFFBEB),
                        ],
                        padding: const EdgeInsets.all(18),
                        borderRadius: BorderRadius.circular(28),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFFBEB),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.info_outline_rounded,
                                color: AppTheme.tertiary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Hasil aplikasi adalah skrining awal. Jika hasil mengarah ke anemia atau ada gejala, lanjutkan pemeriksaan Hb atau CBC.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textSecondary,
                                  height: 1.45,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                color: Colors.white.withValues(alpha: 0.9),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: _SecondaryActionButton(
                          icon: Icons.photo_library_outlined,
                          label: 'Galeri',
                          onPressed: () => Navigator.pushNamed(
                            context,
                            '/capture',
                            arguments: const {'openGallery': true},
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GradientActionButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/capture'),
                          minHeight: 56,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.photo_camera_outlined),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Buka kamera',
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideItem extends StatelessWidget {
  const _GuideItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.74),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: PhotoGuideScreen._ink, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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

class _GuideBadge extends StatelessWidget {
  const _GuideBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.checklist_rounded,
            size: 16,
            color: PhotoGuideScreen._ink,
          ),
          const SizedBox(width: 7),
          Text(
            'Panduan foto',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: PhotoGuideScreen._ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  const _SecondaryActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 7),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, maxLines: 1, softWrap: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
