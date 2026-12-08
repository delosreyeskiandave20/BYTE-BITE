import 'package:flutter/material.dart';

import '../data/connectivity.dart';
import '../l10n/app_text.dart';
import '../theme/app_theme.dart';
import 'home_app_bar.dart' show showLanguagePicker;
import 'motoscan_wordmark.dart';

/// The menu that slides in from the left: the seller dashboard and scan
/// history, then Settings (language, account & security, login history),
/// Support (help, report, about) and Log out.
class AppMenuDrawer extends StatelessWidget {
  const AppMenuDrawer({
    required this.onSellerDashboard,
    required this.onScanHistory,
    required this.onLoginHistory,
    required this.onAccountSecurity,
    required this.onReport,
    required this.onHelp,
    required this.onAbout,
    this.onLogOut,
    this.sellerName,
    this.onAccountActivity,
    this.onPrivacy,
    this.onAdmin,
    super.key,
  });

  /// Opens Account activity; shown to a signed-in seller when set.
  final VoidCallback? onAccountActivity;

  /// Opens Privacy & security; shown when set.
  final VoidCallback? onPrivacy;

  /// Opens Admin review; set only for an admin.
  final VoidCallback? onAdmin;

  /// Opens the shop owner's dashboard, or the sign-in page first.
  final VoidCallback onSellerDashboard;
  final VoidCallback onScanHistory;
  final VoidCallback onLoginHistory;

  /// Opens Account & security: name, password, deleting the account.
  final VoidCallback onAccountSecurity;
  final VoidCallback onReport;
  final VoidCallback onHelp;
  final VoidCallback onAbout;

  /// Logs the seller out; null when no seller is signed in.
  final VoidCallback? onLogOut;

  /// The signed-in seller's name (their nickname), shown at the top; null
  /// when signed
  /// out. Account & security and Login history show only when it is set.
  final String? sellerName;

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
                if (sellerName case final name?)
                  Padding(
                    key: const ValueKey('menu-signed-in-as'),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(
                      tr('Signed in as {name}', {'name': name}),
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
                if (onAdmin case final openAdmin? when online)
                  item(
                    'menu-admin',
                    Icons.admin_panel_settings_outlined,
                    'Admin review',
                    openAdmin,
                    subtitle: 'Reports and sellers',
                  ),
                item(
                  'menu-scan-history',
                  Icons.center_focus_strong_outlined,
                  'Scan history',
                  onScanHistory,
                ),
                const SizedBox(height: 6),
                Divider(height: 1, color: AppColors.line),

                // Settings: language, and the seller's account.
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
                // Only for a signed-in seller account.
                if (sellerName != null) ...[
                  item(
                    'menu-account-security',
                    Icons.manage_accounts_outlined,
                    'Account & security',
                    onAccountSecurity,
                    subtitle: 'Name and password',
                  ),
                  item(
                    'menu-login-history',
                    Icons.history_rounded,
                    'Login history',
                    onLoginHistory,
                    subtitle: 'Date, time, device and place',
                  ),
                  if (onAccountActivity case final openActivity?)
                    item(
                      'menu-account-activity',
                      Icons.fact_check_outlined,
                      'Account activity',
                      openActivity,
                      subtitle: 'Changes to your account and shop',
                    ),
                ],
                Divider(height: 1, color: AppColors.line),

                // Support: help, reporting a problem, and about the app.
                const _SectionTitle('Support'),
                item('menu-help', Icons.help_outline_rounded, 'Help', onHelp),
                item(
                  'menu-report',
                  Icons.flag_outlined,
                  'Report a problem',
                  onReport,
                ),
                if (onPrivacy case final openPrivacy?)
                  item(
                    'menu-privacy',
                    Icons.privacy_tip_outlined,
                    'Privacy & security',
                    openPrivacy,
                  ),
                item(
                  'menu-about',
                  Icons.info_outline_rounded,
                  'About MotoScan',
                  onAbout,
                  subtitle: 'Version and developers',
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
