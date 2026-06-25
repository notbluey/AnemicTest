import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/screening_subject_data.dart';
import '../providers/screening_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/soft_background.dart';
import '../widgets/soft_panel.dart';

class ScreeningDataScreen extends StatefulWidget {
  const ScreeningDataScreen({super.key});

  @override
  State<ScreeningDataScreen> createState() => _ScreeningDataScreenState();
}

class _ScreeningDataScreenState extends State<ScreeningDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  final _ageController = TextEditingController();

  String _sex = '';
  String _pregnancyStatus = 'Tidak hamil';

  @override
  void dispose() {
    _identityController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _setSex(String value) {
    setState(() {
      _sex = value;
      if (value == 'Laki-laki') {
        _pregnancyStatus = 'Tidak berlaku';
      } else {
        _pregnancyStatus = 'Tidak hamil';
      }
    });
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    if (_sex.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jenis kelamin terlebih dahulu')),
      );
      return;
    }

    final data = ScreeningSubjectData(
      identity: _identityController.text.trim().isEmpty
          ? null
          : _identityController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      sex: _sex,
      pregnancyStatus: _sex == 'Laki-laki' ? 'Tidak berlaku' : _pregnancyStatus,
    );

    context.read<ScreeningProvider>().setSubjectData(data);
    Navigator.pushNamed(context, '/photo-guide');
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
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Form(
                    key: _formKey,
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
                            _StepBadge(
                              icon: Icons.person_outline_rounded,
                              label: 'Data pasien',
                              color: accents.sky,
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Data pasien',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Data ini dipakai untuk konteks hasil dan identitas riwayat, bukan input utama model citra.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppTheme.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SoftPanel(
                          colors: const [Colors.white, Color(0xFFF9FAFB)],
                          padding: const EdgeInsets.all(18),
                          borderRadius: BorderRadius.circular(28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _TextInput(
                                controller: _identityController,
                                label: 'Nama / inisial',
                                hint: 'Opsional untuk riwayat',
                                icon: Icons.badge_outlined,
                              ),
                              const SizedBox(height: 14),
                              _TextInput(
                                controller: _ageController,
                                label: 'Umur',
                                hint: 'Contoh: 21',
                                icon: Icons.cake_outlined,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (value) {
                                  final age = int.tryParse(value?.trim() ?? '');
                                  if (age == null) return 'Umur wajib diisi';
                                  if (age < 1 || age > 120) {
                                    return 'Umur harus 1-120 tahun';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 18),
                              _SegmentedField(
                                label: 'Jenis kelamin',
                                value: _sex,
                                options: const [
                                  _SegmentOption(value: 'Perempuan'),
                                  _SegmentOption(value: 'Laki-laki'),
                                ],
                                onChanged: _setSex,
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                child: _sex != 'Perempuan'
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        key: const ValueKey('pregnancy-field'),
                                        padding: const EdgeInsets.only(top: 18),
                                        child: _SegmentedField(
                                          label: 'Status kehamilan',
                                          value: _pregnancyStatus,
                                          options: const [
                                            _SegmentOption(
                                              value: 'Tidak hamil',
                                            ),
                                            _SegmentOption(value: 'Hamil'),
                                          ],
                                          onChanged: (value) => setState(
                                            () => _pregnancyStatus = value,
                                          ),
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
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                color: Colors.white.withValues(alpha: 0.9),
                child: SafeArea(
                  top: false,
                  child: GradientActionButton(
                    onPressed: _continue,
                    minHeight: 56,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_forward_rounded),
                        SizedBox(width: 10),
                        Text('Lanjut ke panduan foto'),
                      ],
                    ),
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

class _TextInput extends StatelessWidget {
  const _TextInput({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.74),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _SegmentOption {
  const _SegmentOption({required this.value});

  final String value;
}

class _SegmentedField extends StatelessWidget {
  const _SegmentedField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<_SegmentOption> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              Expanded(
                child: _SegmentCard(
                  option: options[i],
                  selected: options[i].value == value,
                  onTap: () => onChanged(options[i].value),
                ),
              ),
              if (i != options.length - 1) const SizedBox(width: 10),
            ],
          ],
        ),
      ],
    );
  }
}

class _SegmentCard extends StatelessWidget {
  const _SegmentCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _SegmentOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primary.withValues(alpha: 0.10)
                : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppTheme.primary : AppTheme.outline,
              width: selected ? 1.6 : 1.1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  option.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.primary,
                  size: 18,
                ),
              ],
            ],
          ),
        ),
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

class _StepBadge extends StatelessWidget {
  const _StepBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.textPrimary),
          const SizedBox(width: 7),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
