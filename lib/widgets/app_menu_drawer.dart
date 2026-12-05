import 'package:flutter/material.dart';

import '../data/connectivity.dart';
import '../l10n/app_text.dart';
import '../theme/app_theme.dart';
import 'home_app_bar.dart' show showLanguagePicker;
import 'motoscan_wordmark.dart';

/// The menu that slides in from the left: scan and login history, report,
/// help and about, then Settings (language) and Log out.
class AppMenuDrawer extends StatelessWidget {
  const AppMenuDrawer({
    required this.onSellerDashboard,
    required this.onScanHistory,
    required this.onLoginHistory,
    required this.onReport,
    required this.onHelp,
    required this.onAbout,
    this.onLogOut,
    this.sellerEmail,
    super.key,
  });

  /// Opens the shop owner's dashboard, or the sign-in page first.
  final VoidCallback onSellerDashboard;
  final VoidCallback onScanHistory;
  final VoidCallback onLoginHistory;
  final VoidCallback onReport;
  final VoidCallback onHelp;
  final VoidCallback onAbout;

  /// Logs the seller out; null when no seller is signed in.
  final VoidCallback? onLogOut;

  /// The signed-in seller's email, shown at the top; null when signed out.
  final String? sellerEmail;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      key: const ValueKey('app-menu'),
      backgroundColor: AppColors.paper,
      child: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([appLanguage, connectivity]),
          builder: (context, _) {
            final online = connectivity.isOnline;
            // Closes the menu, then does [action].
            VoidCallback close(VoidCallback action) => () {
              Navigator.of(context).pop();
              action();
            };
            Widget item(
              String key,
              IconData icon,
              String title,
              VoidCallback onTap, {
              String? subtitle,
            }) => ListTile(
              key: ValueKey(key),
              leading: Icon(icon, color: AppColors.inkSoft),
              title: AppText(title, style: TextStyle(color: AppColors.ink)),
              subtitle: subtitle == null
                  ? null
                  : AppText(subtitle, style: TextStyle(color: AppColors.muted)),
              onTap: close(onTap),
            );
            return ListView(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 20),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Row(
                    children: [
                      const Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: MotoScanWordmark(size: 22),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _ModeChip(online: online),
                    ],
                  ),
                ),
                if (sellerEmail case final email?)
                  Padding(
                    key: const ValueKey('menu-signed-in-as'),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(
                      tr('Signed in as {email}', {'email': email}),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.inkSoft, fontSize: 12),
                    ),
                  ),
                Divider(height: 1, color: AppColors.line),
                const SizedBox(height: 6),
                // The seller dashboard needs internet.
                if (online)
                  item(
                    'menu-seller-dashboard',
                    Icons.dashboard_outlined,
                    'Seller dashboard',
                    onSellerDashboard,
                    subtitle: 'Manage your shop and items',
                  ),
                item(
                  'menu-scan-history',
                  Icons.center_focus_strong_outlined,
                  'Scan history',
                  onScanHistory,
                ),
                item(
                  'menu-login-history',
                  Icons.history_rounded,
                  'Login history',
                  onLoginHistory,
                  subtitle: 'Date, time, device and place',
                ),
                item(
                  'menu-report',
                  Icons.flag_outlined,
                  'Report a problem',
                  onReport,
                ),
                item('menu-help', Icons.help_outline_rounded, 'Help', onHelp),
                item(
                  'menu-about',
                  Icons.info_outline_rounded,
                  'About MotoScan',
                  onAbout,
                  subtitle: 'Version and developers',
                ),
                const SizedBox(height: 6),
                Divider(height: 1, color: AppColors.line),

                // Settings.
                const _SectionTitle('Settings'),
                ListTile(
                  key: const ValueKey('menu-language'),
                  leading: Icon(
                    Icons.translate_rounded,
                    color: AppColors.inkSoft,
                  ),
                  title: AppText(
                    'Language',
                    style: TextStyle(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    appLanguage.language.label,
                    style: TextStyle(color: AppColors.muted),
                  ),
                  onTap: () => showLanguagePicker(context),
                ),
                if (onLogOut case final logOut?) ...[
                  Divider(height: 1, color: AppColors.line),
                  ListTile(
                    key: const ValueKey('menu-log-out'),
                    leading: Icon(
                      Icons.logout_rounded,
                      color: AppColors.danger,
                    ),
                    title: AppText(
                      'Log out',
                      style: TextStyle(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: close(logOut),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
      child: AppText(
        text,
        style: TextStyle(
          color: AppColors.muted,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// "Online" in green or "Offline" in grey.
class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final color = online ? AppColors.success : AppColors.muted;
    return Container(
      key: ValueKey(online ? 'menu-mode-online' : 'menu-mode-offline'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          AppText(
            online ? 'Online' : 'Offline',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
