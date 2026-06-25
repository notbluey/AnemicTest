import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/screening_result.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';
import '../widgets/disclaimer_card.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/soft_background.dart';
import '../widgets/soft_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const _primaryInk = AppTheme.textPrimary;
  static const _softNeutral = Color(0xFFF9FAFB);
  static const _panelNeutral = Color(0xFFFFFFFF);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ScreeningResult> _history = const [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() => _history = HistoryService.instance.getHistory());
  }

  Future<void> _openRoute(String routeName) async {
    await Navigator.pushNamed(context, routeName);
    if (mounted) _loadHistory();
  }

  void _showEducation() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const _EducationSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accents = theme.extension<AppAccentColors>()!;
    final lastResult = _history.isEmpty ? null : _history.first;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _BrandHeader(),
                      const SizedBox(height: 22),
                      _GreetingCard(
                        onStart: () => _openRoute('/screening-data'),
                      ),
                      const SizedBox(height: 20),
                      _SummarySection(
                        total: _history.length,
                        lastResult: lastResult,
                      ),
                      const SizedBox(height: 20),
                      _QuickAccessSection(
                        outlineColor: accents.outline,
                        onHistory: () => _openRoute('/history'),
                        onEducation: _showEducation,
                        onGuide: () => _openRoute('/photo-guide'),
                      ),
                      const SizedBox(height: 18),
                      const DisclaimerCard(
                        text: 'Alat bantu skrining, bukan diagnosis.',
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

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.84),
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppTheme.softShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/anemic logo.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AnemicTest',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: HomeScreen._primaryInk,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Skrining konjungtiva berbasis AI',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SoftPanel(
      colors: const [HomeScreen._panelNeutral, Colors.white],
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.outline),
                ),
                child: const Icon(
                  Icons.medical_information_outlined,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Mulai Skrining Baru',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: HomeScreen._primaryInk,
                    fontWeight: FontWeight.w900,
                    height: 1.12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Foto konjungtiva palpebral, pilih area yang jelas, lalu lihat hasil AI sebagai skrining awal.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          GradientActionButton(
            onPressed: onStart,
            minHeight: 58,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.medical_services_outlined),
                SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Mulai Pemeriksaan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.total, required this.lastResult});

  final int total;
  final ScreeningResult? lastResult;

  @override
  Widget build(BuildContext context) {
    final lastLabel = lastResult == null
        ? 'Belum ada'
        : lastResult!.isAnemia
        ? 'Terindikasi anemia'
        : 'Non-anemia';
    final lastMeta = lastResult == null
        ? 'Mulai pemeriksaan pertama'
        : DateFormat('dd MMM yyyy').format(lastResult!.timestamp);

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title: 'Jumlah pemeriksaan',
            value: '$total',
            caption: total == 0 ? 'Belum tersimpan' : 'Data riwayat',
            icon: Icons.checklist_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: 'Hasil terakhir',
            value: lastLabel,
            caption: lastMeta,
            icon: Icons.show_chart_rounded,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
  });

  final String title;
  final String value;
  final String caption;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 132,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppTheme.outline.withValues(alpha: 0.72)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ),
              _MetricIcon(icon: icon),
            ],
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricIcon extends StatelessWidget {
  const _MetricIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outline.withValues(alpha: 0.65)),
      ),
      child: Icon(icon, color: AppTheme.primary, size: 18),
    );
  }
}

class _QuickAccessSection extends StatelessWidget {
  const _QuickAccessSection({
    required this.outlineColor,
    required this.onHistory,
    required this.onEducation,
    required this.onGuide,
  });

  final Color outlineColor;
  final VoidCallback onHistory;
  final VoidCallback onEducation;
  final VoidCallback onGuide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SoftPanel(
      colors: const [Colors.white, HomeScreen._softNeutral],
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Akses cepat',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _QuickAccessButton(
                  icon: Icons.receipt_long_rounded,
                  label: 'Riwayat',
                  outlineColor: outlineColor,
                  onPressed: onHistory,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAccessButton(
                  icon: Icons.local_library_rounded,
                  label: 'Edukasi',
                  outlineColor: outlineColor,
                  onPressed: onEducation,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAccessButton(
                  icon: Icons.center_focus_strong_rounded,
                  label: 'Panduan Foto',
                  outlineColor: outlineColor,
                  onPressed: onGuide,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAccessButton extends StatelessWidget {
  const _QuickAccessButton({
    required this.icon,
    required this.label,
    required this.outlineColor,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color outlineColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.white.withValues(alpha: 0.78),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          height: 102,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: outlineColor.withValues(alpha: 0.75)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _QuickAccessIcon(icon: icon),
                  const Spacer(),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: outlineColor.withValues(alpha: 0.62),
                      ),
                    ),
                    child: const Icon(
                      Icons.north_east_rounded,
                      color: AppTheme.textSecondary,
                      size: 13,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w900,
                  height: 1.16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAccessIcon extends StatelessWidget {
  const _QuickAccessIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.outline.withValues(alpha: 0.65)),
      ),
      child: Icon(icon, color: AppTheme.primary, size: 19),
    );
  }
}

class _EducationSheet extends StatelessWidget {
  const _EducationSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3F4F6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.menu_book_outlined,
                    color: HomeScreen._primaryInk,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Edukasi anemia',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Anemia perlu dipastikan melalui pemeriksaan hemoglobin atau CBC. Gunakan hasil aplikasi sebagai sinyal awal untuk memutuskan pemeriksaan lanjutan, terutama bila ada keluhan lemas, pucat, pusing, atau sesak.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
