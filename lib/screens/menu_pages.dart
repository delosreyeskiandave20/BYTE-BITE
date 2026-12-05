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
