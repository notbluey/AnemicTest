import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/screening_result.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';
import '../widgets/soft_background.dart';
import '../widgets/soft_panel.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<ScreeningResult> _results = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _results = HistoryService.instance.getHistory();
    });
  }

  Future<void> _clearAllHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus semua riwayat?'),
        content: const Text(
          'Semua hasil skrining yang tersimpan akan dihapus permanen dari perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Hapus semua'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await HistoryService.instance.clearHistory();
      _loadHistory();
    }
  }

  Future<void> _deleteHistoryItem(ScreeningResult result) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus hasil ini?'),
        content: Text(
          'Hasil ${result.displayIdentity} pada ${DateFormat('dd MMM yyyy, HH:mm').format(result.timestamp)} akan dihapus dari riwayat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await HistoryService.instance.deleteResult(result.id);
      _loadHistory();
    }
  }

  void _showDetailDialog(ScreeningResult result) {
    final dateStr = DateFormat('dd MMM yyyy, HH:mm').format(result.timestamp);
    final isAnemia = result.isAnemia;
    final color = isAnemia ? AppTheme.anemiaColor : AppTheme.nonAnemiaColor;
    final confidence = (result.confidence * 100).toStringAsFixed(1);

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: SoftPanel(
          colors: [
            Colors.white.withValues(alpha: 0.98),
            (isAnemia
                    ? AppTheme.anemiaBackground
                    : AppTheme.nonAnemiaBackground)
                .withValues(alpha: 0.92),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (File(result.imagePath).existsSync())
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.file(
                    File(result.imagePath),
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  height: 140,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: color,
                    size: 36,
                  ),
                ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  result.label,
                  style: TextStyle(color: color, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Keyakinan $confidence%',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                dateStr,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 14),
              _DetailRow(label: 'Identitas', value: result.displayIdentity),
              _DetailRow(
                label: 'Umur',
                value: result.age == null ? '-' : '${result.age} tahun',
              ),
              _DetailRow(label: 'Jenis kelamin', value: result.sex ?? '-'),
              if (result.sex != 'Laki-laki')
                _DetailRow(
                  label: 'Status hamil',
                  value: result.pregnancyStatus ?? '-',
                ),
              const SizedBox(height: 16),
              Text(
                isAnemia
                    ? 'Hasil ini menunjukkan indikasi anemia pada skrining awal berbasis citra.'
                    : 'Hasil ini tidak menunjukkan indikasi dominan anemia pada skrining awal berbasis citra.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.45,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accents = theme.extension<AppAccentColors>()!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    _HistoryTopButton(
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    if (_results.isNotEmpty)
                      _HistoryTopButton(
                        icon: Icons.delete_outline_rounded,
                        onPressed: _clearAllHistory,
                      ),
                  ],
                ),
              ),
              Expanded(
                child: _results.isEmpty
                    ? _buildEmptyState(theme, accents)
                    : _buildHistoryList(theme, accents),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, AppAccentColors accents) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SoftPanel(
          colors: const [Colors.white, Color(0xFFF9FAFB)],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.history_toggle_off_rounded,
                  color: AppTheme.primary,
                  size: 42,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Belum ada riwayat skrining',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Setelah menekan Simpan hasil, data skrining akan muncul di sini untuk dibandingkan kembali.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList(ThemeData theme, AppAccentColors accents) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Text(
          'Riwayat hasil skrining',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Hasil yang Anda simpan tersimpan lokal pada perangkat untuk memudahkan perbandingan skrining berikutnya.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.64),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        SoftPanel(
          colors: [
            Colors.white.withValues(alpha: 0.96),
            const Color(0xFFF9FAFB),
          ],
          child: Row(
            children: [
              Expanded(
                child: _HistoryMetric(
                  label: 'Total',
                  value: '${_results.length}',
                ),
              ),
              Expanded(
                child: _HistoryMetric(
                  label: 'Terbaru',
                  value: DateFormat('dd/MM').format(_results.first.timestamp),
                ),
              ),
              Expanded(
                child: _HistoryMetric(
                  label: 'Status',
                  value: _results.first.label,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final result in _results) ...[
          _HistoryItemCard(
            result: result,
            onTap: () => _showDetailDialog(result),
            onDelete: () => _deleteHistoryItem(result),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _HistoryItemCard extends StatelessWidget {
  const _HistoryItemCard({
    required this.result,
    required this.onTap,
    required this.onDelete,
  });

  final ScreeningResult result;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAnemia = result.isAnemia;
    final color = isAnemia ? AppTheme.anemiaColor : AppTheme.nonAnemiaColor;
    final confidence = (result.confidence * 100).toStringAsFixed(1);
    final dateStr = DateFormat('dd MMM yyyy, HH:mm').format(result.timestamp);

    return SoftPanel(
      onTap: onTap,
      colors: [
        Colors.white.withValues(alpha: 0.95),
        (isAnemia ? AppTheme.anemiaBackground : AppTheme.nonAnemiaBackground)
            .withValues(alpha: 0.74),
      ],
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.18), Colors.white],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: _Thumbnail(path: result.imagePath, color: color),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    result.label,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  result.displayIdentity,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateStr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.56),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Keyakinan $confidence%',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Icon(Icons.arrow_forward_ios_rounded, color: color, size: 17),
              const SizedBox(height: 8),
              IconButton(
                tooltip: 'Hapus hasil ini',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                color: AppTheme.error,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.path, required this.color});

  final String path;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (File(path).existsSync()) {
      return Image.file(File(path), fit: BoxFit.cover);
    }

    return Container(
      color: Colors.white,
      child: Icon(Icons.image_outlined, color: color),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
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
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTopButton extends StatelessWidget {
  const _HistoryTopButton({required this.icon, required this.onPressed});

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

class _HistoryMetric extends StatelessWidget {
  const _HistoryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.54),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
