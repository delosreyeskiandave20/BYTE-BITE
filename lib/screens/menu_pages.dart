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
import '../widgets/zoomable_image.dart';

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
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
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
          side: BorderSide(color: AppColors.line),
        ),
        child: ListTile(
          leading: Icon(icon, color: AppColors.muted),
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
              'town is saved, never your exact location. See a device you '
              'do not know? Log it out, then change your password.',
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
                  return _LoginList(store: store, records: records);
                },
              ),
          ],
        );
      },
    );
  }
}

/// The sign-ins, each with its status, and the log-out actions.
class _LoginList extends StatelessWidget {
  const _LoginList({required this.store, required this.records});

  final ShopStore store;
  final List<LoginRecord> records;

  bool _isThisDevice(LoginRecord record) =>
      record.id.isNotEmpty && record.id == store.loginSessionId;

  /// Sign-ins on other devices that may still be signed in.
  List<LoginRecord> get _others => [
    for (final record in records)
      if (record.id.isNotEmpty && !record.isEnded && !_isThisDevice(record))
        record,
  ];

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(title),
        content: AppText(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('login-log-out-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const AppText('Log out'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String done,
  ) async {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: AppText(done)));
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: const AppText(
            'Could not log out that device. Check your internet and try '
            'again.',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _logOutOne(BuildContext context, LoginRecord record) async {
    final ok = await _confirm(
      context,
      title: 'Log out this device?',
      message:
          'It is signed out of your seller account the next time MotoScan '
          'is open there with internet.',
    );
    if (!ok || !context.mounted) return;
    await _run(
      context,
      () => store.logOutLogin(record.id),
      'That device is logged out.',
    );
  }

  Future<void> _logOutOthers(BuildContext context) async {
    final ok = await _confirm(
      context,
      title: 'Log out all other devices?',
      message:
          'Every device except this one is signed out of your seller '
          'account. This device stays signed in.',
    );
    if (!ok || !context.mounted) return;
    await _run(
      context,
      () => store.logOutOtherLogins(records),
      'All other devices are logged out.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final others = _others;
    return Column(
      key: const ValueKey('login-history'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (others.isNotEmpty) ...[
          OutlinedButton.icon(
            key: const ValueKey('login-log-out-others'),
            onPressed: () => _logOutOthers(context),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const AppText('Log out all other devices'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: BorderSide(color: AppColors.danger.withValues(alpha: 0.5)),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        for (final (index, record) in records.indexed)
          _LoginTile(
            record: record,
            isThisDevice: _isThisDevice(record),
            isLatest: index == 0,
            onLogOut:
                record.id.isEmpty || record.isEnded || _isThisDevice(record)
                ? null
                : () => _logOutOne(context, record),
          ),
      ],
    );
  }
}

/// One sign-in: the device, when and where, and whether it is still in.
class _LoginTile extends StatelessWidget {
  const _LoginTile({
    required this.record,
    required this.isThisDevice,
    required this.isLatest,
    required this.onLogOut,
  });

  final LoginRecord record;
  final bool isThisDevice;
  final bool isLatest;

  /// Null when there is nothing to log out.
  final VoidCallback? onLogOut;

  IconData get _deviceIcon => switch (record.device) {
    'Android' => Icons.phone_android_rounded,
    'iPhone' => Icons.phone_iphone_rounded,
    'Web' => Icons.language_rounded,
    'Windows' || 'Mac' => Icons.laptop_rounded,
    _ => Icons.devices_other_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final ended = record.isEnded;
    final accent = isThisDevice
        ? AppColors.success
        : ended
        ? AppColors.muted
        : AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        key: ValueKey('login-${record.id}'),
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isThisDevice
                ? AppColors.success.withValues(alpha: 0.5)
                : AppColors.line,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isThisDevice
                    ? AppColors.successSoft
                    : ended
                    ? AppColors.noticeSoft
                    : AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_deviceIcon, color: accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.device.isEmpty ? tr('Device') : record.device,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatDateTime(record.at),
                    style: const TextStyle(
                      color: AppColors.inkSoft,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    record.place.isEmpty
                        ? tr('Location not available')
                        : record.place,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (isThisDevice)
                        const _LoginChip(
                          'This device',
                          color: AppColors.success,
                          background: AppColors.successSoft,
                        )
                      else if (ended)
                        const _LoginChip(
                          'Logged out',
                          color: AppColors.muted,
                          background: AppColors.noticeSoft,
                        ),
                      if (isLatest)
                        const _LoginChip(
                          'Latest',
                          color: AppColors.primary,
                          background: AppColors.primarySoft,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (onLogOut case final logOut?)
              TextButton(
                key: ValueKey('login-log-out-${record.id}'),
                onPressed: logOut,
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const AppText(
                  'Log out',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A small status label on a sign-in.
class _LoginChip extends StatelessWidget {
  const _LoginChip(this.text, {required this.color, required this.background});

  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: AppText(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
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

/// One Help question: numbered steps, a screenshot of the screen they are
/// about, and an optional note.
class _HelpTopic {
  const _HelpTopic({
    required this.icon,
    required this.question,
    required this.steps,
    required this.screenshot,
    this.note,
  });

  final IconData icon;
  final String question;
  final List<String> steps;

  /// A screenshot in `assets/help/`.
  final String screenshot;
  final String? note;
}

/// Step-by-step answers, each with a screenshot, to what users ask most.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const _topics = [
    _HelpTopic(
      icon: Icons.search_rounded,
      question: 'How do I find a part?',
      steps: [
        'Tap the Search button at the top of the home screen.',
        'Type the part name or part number, or tap a category like Engine '
            'or Brakes.',
        'Tap a part to see its details.',
      ],
      screenshot: 'assets/help/find_part.jpg',
      note: 'Searching parts works offline.',
    ),
    _HelpTopic(
      icon: Icons.center_focus_strong_outlined,
      question: 'How does Scan work?',
      steps: [
        'Tap Scan at the bottom of the screen.',
        'Tap Take a photo, or Upload to use a picture from your phone.',
        'Wait a moment and the AI names the part.',
      ],
      screenshot: 'assets/help/scan.jpg',
      note:
          'Scan needs internet. Your past scans are in Scan history in '
          'the menu.',
    ),
    _HelpTopic(
      icon: Icons.straighten_rounded,
      question: 'Where are the sizes for my motorcycle?',
      steps: [
        'On the home screen, scroll down and tap Sizes.',
        'Choose your motorcycle at the top.',
        'Tap a size, like Front tire or Battery, to see a photo.',
      ],
      screenshot: 'assets/help/sizes.jpg',
      note: 'Sizes work offline.',
    ),
    _HelpTopic(
      icon: Icons.storefront_outlined,
      question: 'How do I buy from a shop?',
      steps: [
        'Tap Shop at the bottom of the screen.',
        'Pick a shop, then tap the item you want.',
        'Scroll down and tap Message seller to ask or order.',
      ],
      screenshot: 'assets/help/buy.jpg',
      note: 'Shops need internet.',
    ),
    _HelpTopic(
      icon: Icons.wifi_off_rounded,
      question: 'What works offline?',
      steps: [
        'With no signal, a black Offline mode bar shows at the top.',
        'Searching parts, motorcycle sizes, scan history and your saved '
            'shop still work.',
        'Shops, messages, Scan and the seller dashboard come back when you '
            'are online again.',
      ],
      screenshot: 'assets/help/offline.jpg',
    ),
    _HelpTopic(
      icon: Icons.dashboard_outlined,
      question: 'I sell parts. How do I list my shop?',
      steps: [
        'Open the menu and tap Seller dashboard.',
        'Tap Create owner account and fill in your details.',
        'Add your shop details, picture, location and items.',
      ],
      screenshot: 'assets/help/seller.jpg',
      note: 'The seller dashboard needs internet.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _MenuPage(
      title: 'Help',
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: AppText(
            'Tap a question to see the steps and a picture.',
            style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
          ),
        ),
        for (final topic in _topics)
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
                  leading: Icon(topic.icon, color: AppColors.primary),
                  title: AppText(
                    topic.question,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (index, step) in topic.steps.indexed)
                      _HelpStep(number: index + 1, text: step),
                    if (topic.note case final note?) ...[
                      const SizedBox(height: 2),
                      _HelpNote(note),
                    ],
                    const SizedBox(height: 12),
                    _HelpScreenshot(
                      asset: topic.screenshot,
                      title: topic.question,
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

/// A numbered step in a Help answer.
class _HelpStep extends StatelessWidget {
  const _HelpStep({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: AppText(
                text,
                style: TextStyle(color: AppColors.ink, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A short "good to know" line under the steps.
class _HelpNote extends StatelessWidget {
  const _HelpNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 18, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: AppText(
            text,
            style: TextStyle(
              color: AppColors.inkSoft,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

/// A phone screenshot of the screen a Help answer is about. Tapping it
/// opens it full screen to zoom.
class _HelpScreenshot extends StatelessWidget {
  const _HelpScreenshot({required this.asset, required this.title});

  final String asset;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 190,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line, width: 2),
            ),
            child: ZoomableImage(
              imageAsset: asset,
              title: tr(title),
              child: AspectRatio(
                // The screenshots are 390 x 844 phone screens.
                aspectRatio: 390 / 844,
                child: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          AppText(
            'Tap the picture to zoom',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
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

/// Who is signed in: their initial, name and email.
class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    final letter = (name.trim().isEmpty ? email : name).trim();
    return Container(
      key: const ValueKey('account-header'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Text(
              letter.isEmpty ? '?' : letter.characters.first.toUpperCase(),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.storefront_outlined,
                        size: 13,
                        color: AppColors.success,
                      ),
                      SizedBox(width: 4),
                      AppText(
                        'Seller account',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small heading above a group of account rows.
class _AccountSectionTitle extends StatelessWidget {
  const _AccountSectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
      child: AppText(
        text,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// One account action: an icon, what it does, and an arrow.
class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Red, for actions that cannot be undone.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final accent = danger ? AppColors.danger : AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: danger
                ? AppColors.danger.withValues(alpha: 0.35)
                : AppColors.line,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: danger
                        ? AppColors.dangerSoft
                        : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accent, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        title,
                        style: TextStyle(
                          color: danger ? AppColors.danger : AppColors.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  color: danger ? AppColors.danger : AppColors.faint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The seller's account: name (also the nickname), password, and deleting
/// it.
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
            _AccountHeader(name: fullName, email: account.email),
            const _AccountSectionTitle('Profile & sign-in'),
            _AccountTile(
              key: const ValueKey('account-edit-profile'),
              icon: Icons.person_outline_rounded,
              title: 'Edit profile',
              subtitle: 'Change the name shown in the menu.',
              onTap: () => _editProfile(context, account.displayName),
            ),
            _AccountTile(
              key: const ValueKey('account-change-password'),
              icon: Icons.lock_outline_rounded,
              title: 'Change password',
              subtitle: 'Use a password only you know.',
              onTap: () => _changePassword(context),
            ),
            const _AccountSectionTitle('Danger zone'),
            _AccountTile(
              key: const ValueKey('account-delete'),
              icon: Icons.delete_forever_outlined,
              title: 'Delete account',
              subtitle: 'Removes your shop, items and account for good.',
              danger: true,
              onTap: () => _deleteAccount(context),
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
      message: 'Your name is also your nickname, shown in the menu.',
      fields: [
        _Field(
          'account-full-name',
          'Name (nickname)',
          initial: current,
          maxLength: 60,
        ),
      ],
    );
    if (values == null || !context.mounted) return;
    await _run(
      context,
      () => store.updateFullName(values[0]),
      'Your profile was saved.',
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
          'This deletes your shop, all its items and your account. It '
          'cannot be undone. Type your password to confirm.',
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
