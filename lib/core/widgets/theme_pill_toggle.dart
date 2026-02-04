import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/theme_mode_controller.dart';
import '../theme/app_colors.dart';

class ThemePillToggle extends ConsumerWidget {
  const ThemePillToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider); // ThemeMode
    final isDark = themeMode == ThemeMode.dark;

    final toggle = () {
      final notifier = ref.read(themeModeProvider.notifier);
      if (isDark) {
        notifier.setLight();
      } else {
        notifier.setDark();
      }
    };

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: toggle,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.darkBar.withOpacity(
            0.65,
          ), // base pill (gris/azulado)
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PillOption(
              label: 'Light',
              icon: Icons.wb_sunny_outlined,
              selected: !isDark,
              onTap: toggle,
            ),
            _PillOption(
              label: 'Dark',
              icon: Icons.nightlight_round,
              selected: isDark,
              onTap: toggle,
            ),
          ],
        ),
      ),
    );
  }
}

class _PillOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PillOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: selected
            ? AppColors.brandOrange
            : Colors.transparent, // thumb naranja
        borderRadius: BorderRadius.circular(999),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : Colors.white.withOpacity(0.65),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : Colors.white.withOpacity(0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
