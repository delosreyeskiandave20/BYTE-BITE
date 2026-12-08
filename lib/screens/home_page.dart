import 'package:flutter/material.dart';

import '../data/connectivity.dart';
import '../data/home_catalog.dart';
import '../data/saved_shop.dart';
import '../data/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_menu_drawer.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/part_category_grid.dart';
import '../widgets/vehicle_lookup_card.dart';
import '../l10n/app_text.dart';
import 'menu_pages.dart';
import 'saved_shop_page.dart';
import 'security_pages.dart';

class MotoScanHomePage extends StatefulWidget {
  const MotoScanHomePage({
    required this.onSearch,
    required this.onOwnerSignIn,
    required this.onCategorySelected,
    required this.onViewMotorcycles,
    this.onSearchQuery,
    required this.shopStore,
    this.scrollController,
    super.key,
  });

  final VoidCallback onSearch;
  final VoidCallback onOwnerSignIn;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onViewMotorcycles;

  /// Searches the catalog for [query] (from Scan history).
  final ValueChanged<String>? onSearchQuery;
  final ShopStore shopStore;

  /// Lets the shell scroll Home back to the top when the tab is re-selected.
  final ScrollController? scrollController;

  @override
  State<MotoScanHomePage> createState() => _MotoScanHomePageState();
}

class _MotoScanHomePageState extends State<MotoScanHomePage> {
  /// The signed-in seller's name (also their nickname), or the start of
  /// their email when they gave none; null when nobody is signed in.
  String? _sellerNickname() {
    final account = widget.shopStore.signedInAccount;
    if (account == null) return null;
    final name = account.displayName.trim();
    return name.isNotEmpty ? name : account.email.split('@').first;
  }

  @override
  void initState() {
    super.initState();
    widget.shopStore.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    widget.shopStore.removeListener(_onStoreChanged);
    super.dispose();
  }

  /// Tells the seller when another device logged this one out.
  void _onStoreChanged() {
    if (!mounted) return;
    if (widget.shopStore.takeAccountDisabled()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText(ShopStore.accountDisabledMessage)),
      );
      return;
    }
    if (!widget.shopStore.takeLoggedOutRemotely()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: AppText('You were logged out from another device.'),
      ),
    );
  }

  void _open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: HomeAppBar(onSearch: widget.onSearch),
      // The menu slides in from the left.
      // Follows sign-in, sign-out and name changes.
      drawer: ListenableBuilder(
        listenable: widget.shopStore,
        builder: (context, _) => AppMenuDrawer(
          onSellerDashboard: widget.onOwnerSignIn,
          onScanHistory: () => _open(
            ScanHistoryPage(
              onSearch: (query) {
                Navigator.of(context).pop();
                (widget.onSearchQuery ?? (_) => widget.onSearch())(query);
              },
            ),
          ),
          onAccountSecurity: () =>
              _open(AccountSecurityPage(store: widget.shopStore)),
          onLoginHistory: () => _open(
            LoginHistoryPage(
              store: widget.shopStore,
              onSellerSignIn: widget.onOwnerSignIn,
            ),
          ),
          onReport: () => _open(const ReportPage()),
          onHelp: () => _open(const HelpPage()),
          onAbout: () => _open(const AboutPage()),
          onAccountActivity: () =>
              _open(AccountActivityPage(store: widget.shopStore)),
          onPrivacy: () => _open(
            PrivacySecurityPage(onReport: () => _open(const ReportPage())),
          ),
          onAdmin: widget.shopStore.isAdmin
              ? () => _open(AdminPage(store: widget.shopStore))
              : null,
          sellerName: _sellerNickname(),
          onLogOut: widget.shopStore.signedInEmail == null
              ? null
              : () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await widget.shopStore.signOut();
                  messenger.showSnackBar(
                    const SnackBar(content: AppText('You are logged out.')),
                  );
                },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: widget.scrollController,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Offline: the last-viewed shop, saved on the phone.
              ListenableBuilder(
                listenable: Listenable.merge([connectivity, savedShop]),
                builder: (context, _) {
                  final saved = savedShop.saved;
                  if (connectivity.isOnline || saved == null) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: SavedShopCard(
                      saved: saved,
                      onOpen: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SavedShopPage(saved: saved),
                        ),
                      ),
                    ),
                  );
                },
              ),
              VehicleLookupCard(onViewMotorcycles: widget.onViewMotorcycles),
              const SizedBox(height: AppSpacing.xxl),
              const _SectionTitle('Browse parts'),
              const SizedBox(height: AppSpacing.md),
              PartCategoryGrid(
                categories: homeCategories,
                onCategorySelected: (category) =>
                    widget.onCategorySelected(category.id),
              ),
            ],
          ),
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
    return Semantics(
      header: true,
      child: Text(
        tr(text),
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: AppType.section,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}
