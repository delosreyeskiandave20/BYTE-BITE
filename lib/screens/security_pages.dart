import 'package:flutter/material.dart';

import '../data/account_safety.dart';
import '../data/login_history.dart';
import '../data/problem_report.dart';
import '../data/shop_store.dart';
import '../l10n/app_text.dart';
import '../theme/app_theme.dart';
import 'menu_pages.dart' show formatDateTime;

/// A plain page with a title and a scrolling list.
class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        title: AppText(title),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: children,
        ),
      ),
    );
  }
}

/// A grey note with an icon, for empty lists and errors.
class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.muted),
          const SizedBox(width: 10),
          Expanded(
            child: AppText(
              text,
              style: const TextStyle(color: AppColors.inkSoft, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// A bordered card.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(14), child: child),
        ),
      ),
    );
  }
}

// ------------------------------------------------------ Privacy & security

/// What MotoScan keeps about a user, and what users should do to stay safe.
class PrivacySecurityPage extends StatelessWidget {
  const PrivacySecurityPage({this.onReport, super.key});

  /// Opens Report a problem.
  final VoidCallback? onReport;

  static const _sections = [
    (
      Icons.inventory_2_outlined,
      'What MotoScan keeps',
      [
        'Sellers: your name, email, shop details and items. Your email is '
            'never shown to buyers.',
        'Each seller sign-in: the time, the device and the town only, '
            'never your exact location.',
        'Buyers: the name you type for chat and your messages with shops. '
            'Buyers need no account.',
        'Scan history and pinned or deleted chats stay on your phone.',
      ],
    ),
    (
      Icons.verified_user_outlined,
      'Your part in keeping your account safe',
      [
        'Use a password that only you know, and do not share it with '
            'anyone, even someone who says they are from MotoScan.',
        'Log out after using a shared or borrowed phone.',
        'Check Login history now and then. Log out any device you do not '
            'know, then change your password.',
        'Do not send passwords, PINs or payment codes in chat.',
        'Only list items you really sell, with true prices and photos.',
      ],
    ),
    (
      Icons.shield_outlined,
      'How MotoScan protects you',
      [
        'Passwords are kept by Firebase Authentication. The team cannot '
            'see them.',
        'Everything is sent over a secure (HTTPS) connection.',
        'Only you can change your shop, items and account.',
        'You can block an account in chat, and delete your account any '
            'time in Account & security.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'Privacy & security',
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: AppText(
            'Please read this before you use a seller account.',
            style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
          ),
        ),
        for (final (icon, title, points) in _sections)
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppText(
                        title,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final point in points)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 7),
                          child: Icon(
                            Icons.circle,
                            size: 6,
                            color: AppColors.faint,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppText(
                            point,
                            style: const TextStyle(
                              color: AppColors.inkSoft,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText(
                'See something wrong?',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const AppText(
                'If you think someone else used your account, or you see a '
                'scam or a fake shop, tell the team right away. Choose '
                '"Security or account problem".',
                style: TextStyle(color: AppColors.inkSoft, height: 1.4),
              ),
              if (onReport case final report?) ...[
                const SizedBox(height: 10),
                FilledButton.icon(
                  key: const ValueKey('privacy-report'),
                  onPressed: report,
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  label: const AppText('Report a problem'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------- Account activity

IconData _activityIcon(String kind) => switch (kind) {
  'account-created' => Icons.person_add_alt_1_outlined,
  'name-changed' => Icons.badge_outlined,
  'password-changed' => Icons.lock_reset_rounded,
  'signed-out' || 'device-logged-out' => Icons.logout_rounded,
  'shop-saved' => Icons.storefront_outlined,
  'item-added' => Icons.add_box_outlined,
  'item-edited' => Icons.edit_outlined,
  'item-deleted' => Icons.delete_outline_rounded,
  _ => Icons.history_rounded,
};

/// The list of activity entries, shared by the seller's page and the admin.
class _ActivityList extends StatelessWidget {
  const _ActivityList({required this.log, required this.uid});

  final ActivityLog log;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ActivityRecord>>(
      stream: log.watch(uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _Notice(
            key: ValueKey('activity-error'),
            icon: Icons.cloud_off_outlined,
            text:
                'Could not load the activity. Check your internet and try '
                'again.',
          );
        }
        final records = snapshot.data;
        if (records == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (records.isEmpty) {
          return const _Notice(
            key: ValueKey('activity-empty'),
            icon: Icons.history_rounded,
            text: 'Nothing recorded yet. Changes you make will show here.',
          );
        }
        return Column(
          key: const ValueKey('activity-list'),
          children: [
            for (final record in records)
              _Card(
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _activityIcon(record.kind),
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            record.label,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (record.detail.isNotEmpty)
                            Text(
                              record.detail,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.inkSoft,
                                fontSize: 13,
                              ),
                            ),
                          Text(
                            formatDateTime(record.at),
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Important changes to the seller's account and shop, newest first.
class AccountActivityPage extends StatelessWidget {
  const AccountActivityPage({required this.store, super.key});

  final ShopStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final account = store.signedInAccount;
        return _Page(
          title: 'Account activity',
          children: [
            const AppText(
              'Important changes to your account and shop. See something '
              'you did not do? Change your password and report it.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            if (account == null)
              const _Notice(
                key: ValueKey('activity-signed-out'),
                icon: Icons.lock_outline_rounded,
                text: 'Sign in as a seller to see your account activity.',
              )
            else
              _ActivityList(log: store.activityLog, uid: account.uid),
          ],
        );
      },
    );
  }
}

// ------------------------------------------------------------------ Admin

/// For admins only: problem reports, and every seller with their sign-ins
/// and activity, plus switching a seller account off or on. The security
/// rules refuse all of this to anyone who is not an admin.
class AdminPage extends StatelessWidget {
  const AdminPage({required this.store, super.key});

  final ShopStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (!store.isAdmin) {
          return const _Page(
            title: 'Admin review',
            children: [
              _Notice(
                key: ValueKey('admin-denied'),
                icon: Icons.lock_outline_rounded,
                text: 'Only an admin can open this page.',
              ),
            ],
          );
        }
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: AppColors.paper,
            appBar: AppBar(
              backgroundColor: AppColors.paper,
              foregroundColor: AppColors.ink,
              title: const AppText('Admin review'),
              bottom: const TabBar(
                tabs: [
                  Tab(key: ValueKey('admin-tab-reports'), text: 'Reports'),
                  Tab(key: ValueKey('admin-tab-sellers'), text: 'Sellers'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _AdminReports(access: store.adminAccess),
                _AdminSellers(store: store),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AdminReports extends StatelessWidget {
  const _AdminReports({required this.access});

  final AdminAccess access;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AdminReport>>(
      stream: access.watchReports(),
      builder: (context, snapshot) {
        final reports = snapshot.data;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            if (snapshot.hasError)
              const _Notice(
                icon: Icons.cloud_off_outlined,
                text: 'Could not load the reports.',
              )
            else if (reports == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (reports.isEmpty)
              const _Notice(
                key: ValueKey('admin-reports-empty'),
                icon: Icons.flag_outlined,
                text: 'No reports yet.',
              )
            else
              for (final report in reports)
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            report.category == 'security'
                                ? Icons.gpp_maybe_outlined
                                : Icons.flag_outlined,
                            size: 18,
                            color: report.category == 'security'
                                ? AppColors.danger
                                : AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              reportCategories[report.category] ??
                                  report.category,
                              style: TextStyle(
                                color: report.category == 'security'
                                    ? AppColors.danger
                                    : AppColors.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        report.message,
                        style: const TextStyle(
                          color: AppColors.inkSoft,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        [
                          formatDateTime(report.at),
                          if (report.device.isNotEmpty) report.device,
                          if (report.appVersion.isNotEmpty)
                            'v${report.appVersion}',
                        ].join(' · '),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _AdminSellers extends StatelessWidget {
  const _AdminSellers({required this.store});

  final ShopStore store;

  @override
  Widget build(BuildContext context) {
    final access = store.adminAccess;
    return StreamBuilder<Set<String>>(
      stream: access.watchDisabledSellers(),
      builder: (context, disabledSnapshot) {
        final disabled = disabledSnapshot.data ?? const <String>{};
        return StreamBuilder<List<AdminSeller>>(
          stream: access.watchSellers(),
          builder: (context, snapshot) {
            final sellers = snapshot.data;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                if (snapshot.hasError)
                  const _Notice(
                    icon: Icons.cloud_off_outlined,
                    text: 'Could not load the sellers.',
                  )
                else if (sellers == null)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (sellers.isEmpty)
                  const _Notice(
                    key: ValueKey('admin-sellers-empty'),
                    icon: Icons.storefront_outlined,
                    text: 'No sellers yet.',
                  )
                else
                  for (final seller in sellers)
                    _Card(
                      key: ValueKey('admin-seller-${seller.uid}'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              _AdminSellerPage(store: store, seller: seller),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.storefront_outlined,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  seller.shopName.isEmpty
                                      ? 'Shop'
                                      : seller.shopName,
                                  style: const TextStyle(
                                    color: AppColors.ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  [
                                    if (seller.ownerName.isNotEmpty)
                                      seller.ownerName,
                                    seller.verified
                                        ? 'Verified'
                                        : 'Not verified',
                                  ].join(' · '),
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 13,
                                  ),
                                ),
                                if (disabled.contains(seller.uid))
                                  const Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Text(
                                      'Switched off',
                                      style: TextStyle(
                                        color: AppColors.danger,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.faint,
                          ),
                        ],
                      ),
                    ),
              ],
            );
          },
        );
      },
    );
  }
}

/// One seller, for the admin: switch the account off or on, and read its
/// sign-ins and activity.
class _AdminSellerPage extends StatelessWidget {
  const _AdminSellerPage({required this.store, required this.seller});

  final ShopStore store;
  final AdminSeller seller;

  Future<void> _setDisabled(BuildContext context, bool disable) async {
    final messenger = ScaffoldMessenger.of(context);
    if (disable) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Switch off this seller?'),
          content: const Text(
            'They are signed out and can no longer sign in or change their '
            'shop until you switch them back on.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const ValueKey('admin-disable-confirm'),
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Switch off'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    try {
      await store.setSellerDisabled(seller.uid, disabled: disable);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            disable ? 'Seller switched off.' : 'Seller switched back on.',
          ),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error is StateError ? error.message : 'Could not save. Try again.',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const heading = TextStyle(
      color: AppColors.muted,
      fontSize: 12,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.6,
    );
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        title: Text(seller.shopName.isEmpty ? 'Seller' : seller.shopName),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            StreamBuilder<bool>(
              stream: store.adminAccess.watchDisabled(seller.uid),
              builder: (context, snapshot) {
                final disabled = snapshot.data ?? false;
                return _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        disabled
                            ? 'This account is switched off.'
                            : 'This account is active.',
                        style: TextStyle(
                          color: disabled ? AppColors.danger : AppColors.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      disabled
                          ? FilledButton(
                              key: const ValueKey('admin-enable'),
                              onPressed: () => _setDisabled(context, false),
                              child: const Text('Switch back on'),
                            )
                          : OutlinedButton(
                              key: const ValueKey('admin-disable'),
                              onPressed: () => _setDisabled(context, true),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.danger,
                              ),
                              child: const Text('Switch off this seller'),
                            ),
                    ],
                  ),
                );
              },
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 14, 4, 8),
              child: Text('SIGN-INS', style: heading),
            ),
            StreamBuilder<List<LoginRecord>>(
              stream: store.loginHistory.watch(seller.uid),
              builder: (context, snapshot) {
                final records = snapshot.data;
                if (snapshot.hasError) {
                  return const _Notice(
                    icon: Icons.cloud_off_outlined,
                    text: 'Could not load the sign-ins.',
                  );
                }
                if (records == null) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (records.isEmpty) {
                  return const _Notice(
                    icon: Icons.history_rounded,
                    text: 'No sign-ins recorded yet.',
                  );
                }
                return Column(
                  children: [
                    for (final record in records.take(20))
                      _Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatDateTime(record.at),
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              [
                                record.place.isEmpty
                                    ? 'Location not available'
                                    : record.place,
                                if (record.device.isNotEmpty) record.device,
                                if (record.isEnded) 'Logged out',
                              ].join(' · '),
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 14, 4, 8),
              child: Text('ACTIVITY', style: heading),
            ),
            _ActivityList(log: store.activityLog, uid: seller.uid),
          ],
        ),
      ),
    );
  }
}
