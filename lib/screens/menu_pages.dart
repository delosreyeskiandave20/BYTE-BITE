import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/login_history.dart';
import '../data/problem_report.dart';
import '../data/scan_history.dart';
import '../data/shop_store.dart';
import '../l10n/app_text.dart';
import '../theme/app_theme.dart';
import '../widgets/motoscan_wordmark.dart';

/// "Sat, Dec 5, 2026 · 3:42 PM" in the phone's local time.
String formatDateTime(DateTime at) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final local = at.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'AM' : 'PM';
  return '${days[local.weekday - 1]}, ${months[local.month - 1]} '
      '${local.day}, ${local.year} · $hour:$minute $period';
}

/// A plain page with a title, used by every menu page.
class _MenuPage extends StatelessWidget {
  const _MenuPage({
    required this.title,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        title: AppText(title),
        actions: actions,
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

/// A grey note with an icon, for empty lists and explanations.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, super.key});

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
              style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// A card-like row in a list.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.highlighted = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      // A Material card, so the tap ripple shows on it.
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: highlighted ? AppColors.primary : AppColors.line,
          ),
        ),
        child: ListTile(
          leading: Icon(
            icon,
            color: highlighted ? AppColors.primary : AppColors.muted,
          ),
          title: Text(
            title,
            style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800),
          ),
          subtitle: subtitle == null
              ? null
              : Text(subtitle!, style: TextStyle(color: AppColors.muted)),
          trailing: trailing,
          onTap: onTap,
        ),
      ),
    );
  }
}

// ----------------------------------------------------------- Scan history

/// The parts this phone has scanned with the AI scan, newest first.
class ScanHistoryPage extends StatelessWidget {
  const ScanHistoryPage({required this.onSearch, this.history, super.key});

  /// Searches the catalog for a scanned part.
  final ValueChanged<String> onSearch;

  /// Defaults to the app-wide [scanHistory].
  final ScanHistory? history;

  @override
  Widget build(BuildContext context) {
    final history = this.history ?? scanHistory;
    return ListenableBuilder(
      listenable: history,
      builder: (context, _) {
        final records = history.records;
        return _MenuPage(
          title: 'Scan history',
          actions: [
            if (records.isNotEmpty)
              TextButton(
                key: const ValueKey('scan-history-clear'),
                onPressed: () => _confirmClear(context, history),
                child: const AppText('Clear'),
              ),
          ],
          children: [
            if (records.isEmpty)
              const _Note(
                key: ValueKey('scan-history-empty'),
                icon: Icons.center_focus_strong_outlined,
                text:
                    'No scans yet. Parts you identify with Scan will show '
                    'here, even offline.',
              )
            else
              for (final record in records)
                _Row(
                  icon: Icons.center_focus_strong_outlined,
                  title: record.partName,
                  subtitle: formatDateTime(record.at),
                  trailing: Icon(Icons.search_rounded, color: AppColors.muted),
                  onTap: () => onSearch(
                    record.searchTerm.isEmpty
                        ? record.partName
                        : record.searchTerm,
                  ),
                ),
          ],
        );
      },
    );
  }

  Future<void> _confirmClear(BuildContext context, ScanHistory history) async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Clear scan history?'),
        content: const AppText('This removes every scan from this phone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('scan-history-clear-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const AppText('Clear'),
          ),
        ],
      ),
    );
    if (clear == true) await history.clear();
  }
}

// ---------------------------------------------------------- Login history

/// When and where the seller account was signed in.
class LoginHistoryPage extends StatelessWidget {
  const LoginHistoryPage({required this.store, this.onSellerSignIn, super.key});

  final ShopStore store;

  /// Opens the seller sign-in, when nobody is signed in.
  final VoidCallback? onSellerSignIn;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final account = store.signedInAccount;
        return _MenuPage(
          title: 'Login history',
          children: [
            AppText(
              'When and where your seller account was signed in. Only the '
              'town is saved, never your exact location.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            if (account == null) ...[
              const _Note(
                key: ValueKey('login-history-signed-out'),
                icon: Icons.lock_outline_rounded,
                text: 'Sign in as a seller to see your login history.',
              ),
              if (onSellerSignIn case final signIn?) ...[
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: signIn,
                  icon: const Icon(Icons.login_rounded, size: 18),
                  label: const AppText('Seller sign in'),
                ),
              ],
            ] else
              StreamBuilder<List<LoginRecord>>(
                stream: store.loginHistory.watch(account.uid),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const _Note(
                      key: ValueKey('login-history-error'),
                      icon: Icons.cloud_off_outlined,
                      text:
                          'Could not load your login history. Check your '
                          'internet and try again.',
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
                    return const _Note(
                      key: ValueKey('login-history-empty'),
                      icon: Icons.history_rounded,
                      text:
                          'No sign-ins recorded yet. Your next sign-in will '
                          'show here.',
                    );
                  }
                  return Column(
                    key: const ValueKey('login-history'),
                    children: [
                      for (final (index, record) in records.indexed)
                        _Row(
                          icon: Icons.login_rounded,
                          highlighted: index == 0,
                          title: formatDateTime(record.at),
                          subtitle: [
                            record.place.isEmpty
                                ? tr('Location not available')
                                : record.place,
                            if (record.device.isNotEmpty) record.device,
                          ].join(' · '),
                          trailing: index == 0
                              ? Text(
                                  tr('Latest'),
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              : null,
                        ),
                    ],
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

// --------------------------------------------------------------- Report

/// Tell the team about a problem. Saved to Firebase for the team to read.
class ReportPage extends StatefulWidget {
  const ReportPage({this.send, super.key});

  /// Sends the report; defaults to [sendProblemReport].
  final ReportSender? send;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _message = TextEditingController();
  String _category = reportCategories.keys.first;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.length < 5) {
      _tell('Please describe the problem in a few words.', problem: true);
      return;
    }
    setState(() => _sending = true);
    try {
      var version = '';
      try {
        version = (await PackageInfo.fromPlatform()).version;
      } catch (_) {}
      await (widget.send ?? sendProblemReport)(
        ProblemReport(category: _category, message: text, appVersion: version),
      );
      if (!mounted) return;
      _tell('Thank you! Your report was sent.');
      Navigator.of(context).pop();
    } catch (_) {
      _tell(
        'Could not send your report. Check your internet and try again.',
        problem: true,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _tell(String message, {bool problem = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText(message),
        backgroundColor: problem ? AppColors.danger : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _MenuPage(
      title: 'Report a problem',
      children: [
        AppText(
          'What went wrong? The MotoScan team reads every report.',
          style: TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 12),
        for (final entry in reportCategories.entries)
          RadioListTile<String>(
            key: ValueKey('report-${entry.key}'),
            value: entry.key,
            // ignore: deprecated_member_use
            groupValue: _category,
            // ignore: deprecated_member_use
            onChanged: (value) => setState(() => _category = value!),
            title: AppText(entry.value),
            contentPadding: EdgeInsets.zero,
          ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('report-message'),
          controller: _message,
          minLines: 4,
          maxLines: 8,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: tr('Describe the problem'),
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const ValueKey('report-send'),
          onPressed: _sending ? null : _send,
          icon: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_rounded, size: 18),
          label: const AppText('Send report'),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- Help

/// Short answers to what users ask most.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const _topics = [
    (
      Icons.search_rounded,
      'How do I find a part?',
      'Tap Search on the home screen and type the part, or open a category '
          'like Engine or Electrical. Choose your motorcycle to see parts '
          'that fit it.',
    ),
    (
      Icons.center_focus_strong_outlined,
      'How does Scan work?',
      'Open Scan, take a clear photo of the part, and the AI names it. Scan '
          'needs internet. Your past scans are in Scan history.',
    ),
    (
      Icons.straighten_rounded,
      'Where are the sizes for my motorcycle?',
      'Open Motorcycle sizes from the home screen to see tires, oil, '
          'battery, spark plug and more for each model. Sizes work offline.',
    ),
    (
      Icons.storefront_outlined,
      'How do I buy from a shop?',
      'Open the Shop tab, pick a shop and message the seller in the app. '
          'Shops need internet.',
    ),
    (
      Icons.wifi_off_rounded,
      'What works offline?',
      'Searching parts, motorcycle sizes, scan history and a saved shop work '
          'without signal. Shops, messages, Scan and the seller dashboard '
          'need internet.',
    ),
    (
      Icons.dashboard_outlined,
      'I sell parts. How do I list my shop?',
      'Open Seller dashboard from the menu, create a seller account, then '
          'add your shop details, picture, location and items.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _MenuPage(
      title: 'Help',
      children: [
        for (final (icon, question, answer) in _topics)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: AppColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppColors.line),
              ),
              child: Theme(
                // No divider lines inside the open answer.
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  leading: Icon(icon, color: AppColors.primary),
                  title: AppText(
                    question,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      answer,
                      style: TextStyle(color: AppColors.inkSoft, height: 1.45),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- About

/// The app's version and the team that made it.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  /// The Byte & Bite capstone team.
  static const developers = [
    'Kian Dave F. De Los Reyes',
    'Trexie Ann C. Behagan',
    'James Cliford D. Bugahod',
  ];

  @override
  Widget build(BuildContext context) {
    return _MenuPage(
      title: 'About MotoScan',
      children: [
        const SizedBox(height: 8),
        const Center(child: MotoScanWordmark(size: 30)),
        const SizedBox(height: 10),
        Center(
          child: AppText(
            'Find motorcycle parts that fit, check sizes, and buy from local '
            'shops.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, height: 1.4),
          ),
        ),
        const SizedBox(height: 20),
        FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (context, snapshot) {
            final info = snapshot.data;
            return _Row(
              icon: Icons.info_outline_rounded,
              title: tr('Version'),
              subtitle: info == null
                  ? '…'
                  : info.buildNumber.isEmpty
                  ? info.version
                  : '${info.version} (${info.buildNumber})',
            );
          },
        ),
        _Row(
          icon: Icons.groups_outlined,
          title: tr('Developers'),
          subtitle: 'Byte & Bite · ${developers.join(', ')}',
        ),
        _Row(
          icon: Icons.school_outlined,
          title: tr('Capstone project'),
          subtitle: tr('Made by the Byte & Bite team as a capstone project.'),
        ),
        _Row(
          icon: Icons.description_outlined,
          title: tr('Open-source licenses'),
          trailing: Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          onTap: () =>
              showLicensePage(context: context, applicationName: 'MotoScan'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------- Account & security

/// A short, friendly reason for an account change that failed.
String accountErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-mismatch' => 'The password is wrong.',
      'weak-password' => 'Choose a stronger password.',
      'requires-recent-login' => 'Please log out, sign in again, then try.',
      'too-many-requests' => 'Too many tries. Wait a moment and try again.',
      'network-request-failed' => 'No internet. Connect and try again.',
      _ => error.message ?? 'Something went wrong. Try again.',
    };
  }
  if (error is StateError) return error.message;
  if (error is ArgumentError) return '${error.message}';
  return 'Something went wrong. Try again.';
}

/// The seller's account: profile, nickname, password, and deleting it.
class AccountSecurityPage extends StatelessWidget {
  const AccountSecurityPage({required this.store, super.key});

  final ShopStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final account = store.signedInAccount;
        if (account == null) {
          return const _MenuPage(
            title: 'Account & security',
            children: [
              _Note(
                key: ValueKey('account-signed-out'),
                icon: Icons.lock_outline_rounded,
                text: 'Sign in as a seller to manage your account.',
              ),
            ],
          );
        }
        final fullName = account.displayName.isEmpty
            ? tr('Not set')
            : account.displayName;
        return _MenuPage(
          title: 'Account & security',
          children: [
            _Row(
              icon: Icons.person_outline_rounded,
              title: tr('Edit profile'),
              subtitle: '$fullName · ${account.email}',
              onTap: () => _editProfile(context, account.displayName),
            ),
            _Row(
              icon: Icons.badge_outlined,
              title: tr('Change nickname'),
              subtitle: store.nickname ?? tr('Not set'),
              onTap: () => _changeNickname(context),
            ),
            _Row(
              icon: Icons.password_rounded,
              title: tr('Change password'),
              onTap: () => _changePassword(context),
            ),
            const SizedBox(height: 12),
            Material(
              color: AppColors.dangerSoft,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: AppColors.danger.withValues(alpha: 0.4),
                ),
              ),
              child: ListTile(
                key: const ValueKey('account-delete'),
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: AppColors.danger,
                ),
                title: AppText(
                  'Delete account',
                  style: TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: AppText(
                  'Removes your shop, items and account for good.',
                  style: TextStyle(color: AppColors.danger),
                ),
                onTap: () => _deleteAccount(context),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Shows a form dialog; returns the typed values when saved.
  Future<List<String>?> _form(
    BuildContext context, {
    required String title,
    required List<_Field> fields,
    String saveLabel = 'Save',
    bool danger = false,
    String? message,
  }) {
    return showDialog<List<String>>(
      context: context,
      builder: (context) => _FormDialog(
        title: title,
        fields: fields,
        saveLabel: saveLabel,
        danger: danger,
        message: message,
      ),
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() change,
    String done,
  ) async {
    // Each result replaces the last message at once.
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    try {
      await change();
      messenger.showSnackBar(SnackBar(content: AppText(done)));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: AppText(accountErrorMessage(error)),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _editProfile(BuildContext context, String current) async {
    final values = await _form(
      context,
      title: 'Edit profile',
      fields: [_Field('account-full-name', 'Full name', initial: current)],
    );
    if (values == null || !context.mounted) return;
    await _run(
      context,
      () => store.updateFullName(values[0]),
      'Your profile was saved.',
    );
  }

  Future<void> _changeNickname(BuildContext context) async {
    final values = await _form(
      context,
      title: 'Change nickname',
      message: 'Shown in the menu, e.g. "Signed in as Kian".',
      fields: [
        _Field(
          'account-nickname',
          'Nickname',
          initial: store.nickname ?? '',
          maxLength: 30,
        ),
      ],
    );
    if (values == null || !context.mounted) return;
    await _run(
      context,
      () => store.setNickname(values[0]),
      'Your nickname was saved.',
    );
  }

  Future<void> _changePassword(BuildContext context) async {
    final values = await _form(
      context,
      title: 'Change password',
      fields: const [
        _Field('account-current-password', 'Current password', secret: true),
        _Field('account-new-password', 'New password', secret: true),
        _Field(
          'account-confirm-password',
          'Confirm new password',
          secret: true,
        ),
      ],
    );
    if (values == null || !context.mounted) return;
    if (values[1] != values[2]) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const AppText('The new passwords do not match.'),
            backgroundColor: AppColors.danger,
          ),
        );
      return;
    }
    await _run(
      context,
      () => store.changePassword(
        currentPassword: values[0],
        newPassword: values[1],
      ),
      'Your password was changed.',
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final values = await _form(
      context,
      title: 'Delete account?',
      danger: true,
      saveLabel: 'Delete account',
      message:
          'This deletes your shop, all its items, your nickname and your '
          'account. It cannot be undone. Type your password to confirm.',
      fields: const [
        _Field('account-delete-password', 'Password', secret: true),
      ],
    );
    if (values == null || !context.mounted) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    try {
      await store.deleteAccount(password: values[0]);
      messenger.showSnackBar(
        const SnackBar(content: AppText('Your account was deleted.')),
      );
      navigator.pop();
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: AppText(accountErrorMessage(error)),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }
}

class _Field {
  const _Field(
    this.key,
    this.label, {
    this.initial = '',
    this.secret = false,
    this.maxLength,
  });

  final String key;
  final String label;
  final String initial;
  final bool secret;
  final int? maxLength;
}

class _FormDialog extends StatefulWidget {
  const _FormDialog({
    required this.title,
    required this.fields,
    required this.saveLabel,
    required this.danger,
    this.message,
  });

  final String title;
  final List<_Field> fields;
  final String saveLabel;
  final bool danger;
  final String? message;

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  late final _controllers = [
    for (final field in widget.fields)
      TextEditingController(text: field.initial),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: AppText(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.message case final message?) ...[
              AppText(message, style: TextStyle(color: AppColors.inkSoft)),
              const SizedBox(height: 12),
            ],
            for (final (index, field) in widget.fields.indexed) ...[
              if (index > 0) const SizedBox(height: 10),
              TextField(
                key: ValueKey(field.key),
                controller: _controllers[index],
                obscureText: field.secret,
                autocorrect: !field.secret,
                enableSuggestions: !field.secret,
                maxLength: field.maxLength,
                decoration: InputDecoration(
                  labelText: tr(field.label),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('account-form-save'),
          style: widget.danger
              ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
              : null,
          onPressed: () =>
              Navigator.of(context).pop([for (final c in _controllers) c.text]),
          child: AppText(widget.saveLabel),
        ),
      ],
    );
  }
}
