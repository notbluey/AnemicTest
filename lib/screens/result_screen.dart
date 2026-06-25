import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/screening_result.dart';
import '../providers/screening_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/confidence_gauge.dart';
import '../widgets/disclaimer_card.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/soft_background.dart';
import '../widgets/soft_panel.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  Future<bool> _onWillPop(BuildContext context) async {
    final isSaved = context.read<ScreeningProvider>().isResultSaved;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Tinggalkan hasil?'),
        content: Text(
          isSaved
              ? 'Hasil sudah tersimpan di riwayat. Anda bisa membukanya kembali kapan saja.'
              : 'Hasil ini belum disimpan. Jika Anda kembali sekarang, hasil tidak akan masuk riwayat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, kembali'),
          ),
        ],
      ),
    );
    return shouldLeave ?? false;
  }

  Future<void> _saveResult(
    BuildContext context,
    ScreeningProvider provider,
  ) async {
    await provider.saveCurrentResult();
    if (!context.mounted) return;
    _returnToHome(context, provider);
  }

  void _returnToHome(BuildContext context, ScreeningProvider provider) {
    provider.reset();
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushNamedAndRemoveUntil('/home', (route) => false);
  }

  Future<void> _startNewScreening(
    BuildContext context,
    ScreeningProvider provider,
  ) async {
    if (!provider.isResultSaved) {
      final action = await showDialog<_ResultExitAction>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Hasil belum disimpan'),
          content: const Text(
            'Simpan hasil ini ke riwayat sebelum melakukan tes ulang?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(_ResultExitAction.cancel),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(ctx).pop(_ResultExitAction.skipSave),
              child: const Text('Tes ulang saja'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(ctx).pop(_ResultExitAction.saveThenRestart),
              child: const Text('Simpan dulu'),
            ),
          ],
        ),
      );

      if (!context.mounted ||
          action == null ||
          action == _ResultExitAction.cancel) {
        return;
      }
      if (action == _ResultExitAction.saveThenRestart) {
        await provider.saveCurrentResult();
        if (!context.mounted) return;
      }
    }

    _returnToHome(context, provider);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScreeningProvider>();
    final result = provider.result;
    final isSaved = provider.isResultSaved;
    final theme = Theme.of(context);
    final statusColors = theme.extension<AppStatusColors>()!;

    if (result == null) {
      return const Scaffold(
        body: Center(child: Text('Hasil tidak ditemukan.')),
      );
    }

    final isAnemia = result.isAnemia;
    final resultColor = isAnemia ? statusColors.anemia : statusColors.nonAnemia;
    const neutralTint = Color(0xFFF9FAFB);
    final resultLabel = isAnemia ? 'Terindikasi anemia' : 'Non-anemia';
    final supportLabel = isAnemia
        ? 'Perlu pemeriksaan lanjutan'
        : 'Tetap pantau gejala dan nutrisi';
    final confidencePercent = (result.confidence * 100).toStringAsFixed(1);
    final confidenceBand = _confidenceBand(result.confidence);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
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
                            _RoundSurfaceButton(
                              icon: Icons.arrow_back_rounded,
                              onPressed: () async {
                                final shouldPop = await _onWillPop(context);
                                if (shouldPop && context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              },
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.76),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.insights_rounded,
                                    color: resultColor,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Hasil skrining',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: resultColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Ringkasan hasil skrining',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Model membaca citra konjungtiva yang Anda kirim. Data pasien dipakai untuk konteks hasil dan riwayat pemeriksaan.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.65,
                            ),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SoftPanel(
                          colors: const [Colors.white, neutralTint],
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: resultColor.withValues(
                                              alpha: 0.12,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            supportLabel,
                                            style: TextStyle(
                                              color: resultColor,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          resultLabel,
                                          style: theme.textTheme.headlineSmall
                                              ?.copyWith(
                                                color: resultColor,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Keyakinan AI $confidencePercent% · $confidenceBand',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                color: resultColor.withValues(
                                                  alpha: 0.82,
                                                ),
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          isAnemia
                                              ? 'Gunakan hasil ini sebagai sinyal awal untuk segera memeriksakan kadar hemoglobin.'
                                              : 'Belum terlihat indikasi dominan anemia dari citra ini. Tetap evaluasi jika ada gejala klinis.',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurface
                                                    .withValues(alpha: 0.68),
                                                height: 1.45,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  _CropPreviewCard(
                                    imagePath: result.imagePath,
                                    tint: resultColor,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: _SummaryMetric(
                                      label: 'Probabilitas',
                                      value:
                                          '${(result.probAnemia * 100).toStringAsFixed(0)}%',
                                      tint: neutralTint,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _SummaryMetric(
                                      label: 'Sumber',
                                      value: 'Konjungtiva',
                                      tint: neutralTint,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        _ScreeningDataPanel(result: result),
                        const SizedBox(height: 18),
                        SoftPanel(
                          colors: [
                            Colors.white.withValues(alpha: 0.96),
                            neutralTint,
                          ],
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.donut_large_rounded,
                                    color: resultColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Skor keyakinan model',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              ConfidenceGauge(
                                confidence: result.confidence,
                                color: resultColor,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        SoftPanel(
                          colors: [
                            Colors.white.withValues(alpha: 0.94),
                            const Color(0xFFFFFBEB),
                          ],
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Langkah setelah skrining',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _AdviceRow(
                                icon: Icons.science_outlined,
                                title: 'Konfirmasi laboratorium',
                                description: isAnemia
                                    ? 'Pertimbangkan pemeriksaan hemoglobin atau konsultasi medis untuk memastikan hasil.'
                                    : 'Jika ada gejala seperti lemas, pucat, atau sesak, tetap lakukan evaluasi medis.',
                              ),
                              const SizedBox(height: 12),
                              _AdviceRow(
                                icon: Icons.restaurant_outlined,
                                title: 'Perhatikan asupan zat besi',
                                description:
                                    'Jaga nutrisi dengan sumber zat besi, folat, dan vitamin C sesuai kebutuhan tubuh.',
                              ),
                              const SizedBox(height: 12),
                              _AdviceRow(
                                icon: Icons.monitor_heart_outlined,
                                title: 'Pantau kembali',
                                description: isSaved
                                    ? 'Hasil ini sudah tersimpan sebagai pembanding untuk skrining ulang.'
                                    : 'Tekan Simpan hasil agar data masuk riwayat sebelum melakukan skrining ulang.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const DisclaimerCard(
                          text:
                              'Hasil ini adalah skrining awal berbasis citra. Diagnosis anemia tetap membutuhkan evaluasi medis dan pemeriksaan laboratorium.',
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  color: Colors.white.withValues(alpha: 0.7),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                _startNewScreening(context, provider),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(60),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.restart_alt_rounded, size: 20),
                                SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Tes ulang',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GradientActionButton(
                            onPressed: isSaved
                                ? () => _returnToHome(context, provider)
                                : () => _saveResult(context, provider),
                            minHeight: 56,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isSaved
                                      ? Icons.history_rounded
                                      : Icons.save_outlined,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    isSaved ? 'Dashboard' : 'Simpan hasil',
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
      ),
    );
  }
}

enum _ResultExitAction { cancel, skipSave, saveThenRestart }

String _confidenceBand(double confidence) {
  if (confidence < 0.60) return 'Rendah';
  if (confidence <= 0.80) return 'Sedang';
  return 'Tinggi';
}

class _RoundSurfaceButton extends StatelessWidget {
  const _RoundSurfaceButton({required this.icon, required this.onPressed});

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

class _CropPreviewCard extends StatelessWidget {
  const _CropPreviewCard({required this.imagePath, required this.tint});

  final String imagePath;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final child = File(imagePath).existsSync()
        ? ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.file(
              File(imagePath),
              width: 98,
              height: 120,
              fit: BoxFit.cover,
            ),
          )
        : Container(
            width: 98,
            height: 120,
            alignment: Alignment.center,
            child: Icon(
              Icons.image_not_supported_outlined,
              color: tint,
              size: 28,
            ),
          );

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            tint.withValues(alpha: 0.18),
            Colors.white.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.tint,
  });

  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 92,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.74),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScreeningDataPanel extends StatelessWidget {
  const _ScreeningDataPanel({required this.result});

  final ScreeningResult result;

  @override
  Widget build(BuildContext context) {
    return SoftPanel(
      colors: const [Colors.white, Color(0xFFF9FAFB)],
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Data pasien',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          _DataRow(label: 'Identitas riwayat', value: result.displayIdentity),
          _DataRow(
            label: 'Umur',
            value: result.age == null ? '-' : '${result.age} tahun',
          ),
          _DataRow(label: 'Jenis kelamin', value: result.sex ?? '-'),
          if (result.sex != 'Laki-laki')
            _DataRow(
              label: 'Status hamil',
              value: result.pregnancyStatus ?? '-',
            ),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdviceRow extends StatelessWidget {
  const _AdviceRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
