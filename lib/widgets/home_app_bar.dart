import 'package:flutter/material.dart';

import '../l10n/app_text.dart';
import '../theme/app_theme.dart';
import 'motoscan_wordmark.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({required this.onSearch, super.key});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    LanguageScope.watch(context);
    final isCompact = MediaQuery.sizeOf(context).width < 380;
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      side: const BorderSide(color: AppColors.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: isCompact ? 8 : 12,
      title: Row(
        children: [
          // Opens the menu, which slides in from the left.
          IconButton(
            key: const ValueKey('menu-button'),
            tooltip: tr('Menu'),
            onPressed: () => Scaffold.of(context).openDrawer(),
            style: buttonStyle,
            icon: const Icon(Icons.menu_rounded),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: MotoScanWordmark(size: isCompact ? 21 : 23),
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: isCompact ? 8 : 16),
          child: IconButton(
            tooltip: tr('Search parts'),
            onPressed: onSearch,
            style: buttonStyle,
            icon: const Icon(Icons.search),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(64);
}

/// English / Filipino / Cebuano picker. The choice is remembered.
Future<void> showLanguagePicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => ListenableBuilder(
      listenable: appLanguage,
      builder: (context, _) => SafeArea(
        child: Column(
          key: const ValueKey('language-picker'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                tr('Choose a language'),
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                tr('Part names stay in English, as shops use them.'),
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ),
            for (final language in AppLanguage.values)
              ListTile(
                key: ValueKey('language-${language.code}'),
                title: Text(language.label),
                trailing: language == appLanguage.language
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  appLanguage.choose(language);
                  Navigator.of(sheetContext).pop();
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}
