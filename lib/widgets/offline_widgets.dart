import 'package:flutter/material.dart';

import '../data/connectivity.dart';
import '../theme/app_theme.dart';
import '../l10n/app_text.dart';

/// Shows a slim "Offline mode" bar above every screen while the device has no
/// internet. The screens below keep working; only the shop needs a connection.
class OfflineBannerHost extends StatelessWidget {
  const OfflineBannerHost({required this.child, this.status, super.key});

  final Widget child;

  /// Defaults to the app-wide [connectivity].
  final Connectivity? status;

  @override
  Widget build(BuildContext context) {
    final watcher = status ?? connectivity;
    return ListenableBuilder(
      listenable: watcher,
      child: child,
      builder: (context, child) {
        if (watcher.isOnline) return child!;
        final media = MediaQuery.of(context);
        return Column(
          children: [
            if (watcher.isReconnecting)
              _ReconnectingBar(topInset: media.padding.top)
            else
              _OfflineBar(topInset: media.padding.top),
            Expanded(
              // The bar already covers the status-bar area.
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: child!,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar({required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('offline-banner'),
      color: AppColors.ink,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, topInset + 6, 16, 6),
        child: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              Icon(Icons.cloud_off_rounded, color: Colors.white, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: tr('Offline mode'),
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: tr(' · Parts and specs still work')),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown while switching from offline to online mode: the internet is back
/// and the shop is refreshing.
class _ReconnectingBar extends StatelessWidget {
  const _ReconnectingBar({required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('reconnecting-banner'),
      color: AppColors.primary,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, topInset + 6, 16, 6),
        child: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: tr('Back online'),
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: tr(' · Loading the shop…')),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hides [child] in offline mode (and while switching back to online), for
/// buttons that lead to the online shop such as Buy and Find in shop.
class OnlineFeature extends StatelessWidget {
  const OnlineFeature({required this.child, this.status, super.key});

  final Widget child;
  final Connectivity? status;

  @override
  Widget build(BuildContext context) {
    final watcher = status ?? connectivity;
    return ListenableBuilder(
      listenable: watcher,
      child: child,
      builder: (context, child) =>
          watcher.isOnline ? child! : const SizedBox.shrink(),
    );
  }
}

/// Full-screen notice for online-only screens (the shop, chat, the seller
/// dashboard) while offline. Shows [child] again as soon as the connection is
/// back.
class OnlineOnly extends StatelessWidget {
  const OnlineOnly({
    required this.child,
    this.title = 'The shop needs internet',
    this.message =
        'Live shops, stock and prices load from the internet. Connect to '
        'Wi-Fi or mobile data. The parts library, catalogs and motorcycle '
        'specs still work offline.',
    this.status,
    this.showBackButton = false,
    super.key,
  });

  final Widget child;
  final String title;
  final String message;

  /// Defaults to the app-wide [connectivity].
  final Connectivity? status;

  /// For full-screen pages without an app bar: adds a back button over the
  /// offline notice.
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final watcher = status ?? connectivity;
    return ListenableBuilder(
      listenable: watcher,
      child: child,
      builder: (context, child) {
        if (watcher.isOnline) return child!;
        if (watcher.isReconnecting) {
          return const Center(
            key: ValueKey('online-loading'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 14),
                AppText(
                  'Back online · Loading the shop…',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }
        final notice = OfflineNotice(
          title: title,
          message: message,
          status: watcher,
        );
        if (!showBackButton) return notice;
        return Stack(
          children: [
            Positioned.fill(child: notice),
            const SafeArea(child: BackButton()),
          ],
        );
      },
    );
  }
}

/// The "you're offline" card with a Try again button.
class OfflineNotice extends StatefulWidget {
  const OfflineNotice({
    required this.title,
    required this.message,
    this.status,
    super.key,
  });

  final String title;
  final String message;
  final Connectivity? status;

  @override
  State<OfflineNotice> createState() => _OfflineNoticeState();
}

class _OfflineNoticeState extends State<OfflineNotice> {
  bool _checking = false;

  Future<void> _tryAgain() async {
    setState(() => _checking = true);
    await (widget.status ?? connectivity).check();
    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('offline-notice'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primarySoft,
                  child: Icon(
                    Icons.wifi_off_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tr(widget.title),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tr(widget.message),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  key: const ValueKey('offline-try-again'),
                  onPressed: _checking ? null : _tryAgain,
                  icon: _checking
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 18),
                  label: Text(_checking ? tr('Checking…') : tr('Try again')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
