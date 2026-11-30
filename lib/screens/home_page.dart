import 'package:flutter/material.dart';

import '../data/connectivity.dart';
import '../data/home_catalog.dart';
import '../data/saved_shop.dart';
import '../data/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/part_category_grid.dart';
import '../widgets/vehicle_lookup_card.dart';
import '../l10n/app_text.dart';
import 'saved_shop_page.dart';

class MotoScanHomePage extends StatefulWidget {
  const MotoScanHomePage({
    required this.onSearch,
    required this.onOwnerSignIn,
    required this.onCategorySelected,
    required this.onViewMotorcycles,
    required this.shopStore,
    this.scrollController,
    super.key,
  });

  final VoidCallback onSearch;
  final VoidCallback onOwnerSignIn;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onViewMotorcycles;
  final ShopStore shopStore;

  /// Lets the shell scroll Home back to the top when the tab is re-selected.
  final ScrollController? scrollController;

  @override
  State<MotoScanHomePage> createState() => _MotoScanHomePageState();
}

class _MotoScanHomePageState extends State<MotoScanHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: HomeAppBar(onSearch: widget.onSearch),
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
