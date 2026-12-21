import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../theme.dart';
import 'common.dart';

/// EN / SW segmented control used on the welcome screen and in Settings.
/// Both read and write [appLanguage], so the choice stays in sync.
class LanguageToggle extends StatelessWidget {
  /// The welcome screen turns the toast off so it does not cover its button.
  final bool showToast;

  const LanguageToggle({super.key, this.showToast = true});

  void _select(BuildContext context, int index) {
    if (appLanguage.value == index) return;
    appLanguage.value = index;
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setInt('app_language', index))
        .catchError((_) => false);
    if (!showToast) return;
    showAppToast(
      context,
      index == 0 ? t('Language set to English') : t('Language set to Kiswahili'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, selected, _) {
        return _SegSmall(
          options: const ['EN', 'SW'],
          selected: selected,
          onChanged: (i) => _select(context, i),
        );
      },
    );
  }
}

class _SegSmall extends StatelessWidget {
  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  const _SegSmall({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < options.length; i++)
            PressScale(
              scale: 0.94,
              child: Material(
                color: i == selected ? AppColors.primary : AppColors.surface,
                child: InkWell(
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    child: Text(
                      options[i],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: i == selected ? Colors.white : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
