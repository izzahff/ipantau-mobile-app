import 'package:flutter/material.dart';

import 'ui.dart';

/// Picks a work-progress percentage (0 to 100) without a slider.
///
/// A slider is hard to set exactly with a thumb, so there are two ways in:
/// one tap on a common value (0, 25, 50, 75, 100), or small steps of 5.
/// The screen owns the value; this widget only reports changes.
class KemajuanPicker extends StatelessWidget {
  const KemajuanPicker({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  static const presets = [0, 25, 50, 75, 100];
  static const step = 5;

  void _set(int v) => onChanged(v.clamp(0, 100));

  @override
  Widget build(BuildContext context) {
    final c = context.ip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (i, p) in presets.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _preset(context, p)),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _stepButton(context, const Key('kemajuan-minus'), '−$step', value <= 0 ? null : () => _set(value - step)),
            Expanded(
              child: Column(
                children: [
                  Text('$value%',
                      style: ipMono(context, size: 26, weight: FontWeight.w800, color: c.azure700)),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: IpProgressBar(value: value / 100),
                  ),
                ],
              ),
            ),
            _stepButton(context, const Key('kemajuan-plus'), '+$step', value >= 100 ? null : () => _set(value + step)),
          ],
        ),
      ],
    );
  }

  Widget _preset(BuildContext context, int p) {
    final c = context.ip;
    final on = value == p;
    return Semantics(
      button: true,
      selected: on,
      label: 'Kemajuan $p peratus',
      child: GestureDetector(
        key: Key('kemajuan-preset-$p'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _set(p),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? c.azure50 : c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: on ? c.azure500 : c.line2, width: 1.5),
          ),
          child: Text('$p%',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: on ? c.azure700 : c.text2)),
        ),
      ),
    );
  }

  Widget _stepButton(BuildContext context, Key key, String label, VoidCallback? onTap) {
    final c = context.ip;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label.startsWith('+') ? 'Tambah $step peratus' : 'Kurang $step peratus',
      child: GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 64,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.line2, width: 1.5),
          ),
          child: Text(label,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: enabled ? c.text : c.text3.withValues(alpha: .5))),
        ),
      ),
    );
  }
}
