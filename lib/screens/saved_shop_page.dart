import 'package:flutter/material.dart';

import '../data/price_format.dart';
import '../data/saved_shop.dart';
import '../models/shop.dart';
import '../theme/app_theme.dart';
import '../l10n/app_text.dart';

/// "Saved 30 Nov, 2:15 PM".
String savedTimeLabel(DateTime time) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.hour < 12 ? 'AM' : 'PM';
  return '${time.day} ${months[time.month - 1]}, $hour:$minute $period';
}

/// Home card in offline mode: opens the last-viewed shop saved on the phone.
class SavedShopCard extends StatelessWidget {
  const SavedShopCard({required this.saved, required this.onOpen, super.key});

  final SavedShop saved;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('saved-shop-card'),
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.primaryBorder),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primarySoft,
                child: Icon(Icons.storefront_rounded, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'SAVED FOR OFFLINE',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      saved.shop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      tr('{count} items · saved {time}', {
                        'count': saved.shop.products.length,
                        'time': savedTimeLabel(saved.savedAt),
                      }),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

/// The last-viewed shop, shown from what was saved on the phone. Prices and
/// stock are as of the save time.
class SavedShopPage extends StatelessWidget {
  const SavedShopPage({required this.saved, this.store, super.key});

  final SavedShop saved;

  /// Where the photos are; defaults to the app-wide [savedShop].
  final SavedShopStore? store;

  @override
  Widget build(BuildContext context) {
    final shop = saved.shop;
    final photos = store ?? savedShop;
    final items = [
      ...shop.products.where((item) => item.isAvailable),
      ...shop.products.where((item) => !item.isAvailable),
    ];
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        title: Text(shop.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: CustomScrollView(
        key: const ValueKey('saved-shop-page'),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            sliver: SliverList.list(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.noticeSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        color: AppColors.inkSoft,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          tr(
                            'Saved {time}. Prices and stock may have changed; '
                            'ask the shop to confirm.',
                            {'time': savedTimeLabel(saved.savedAt)},
                          ),
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 16,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        shop.location,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                if (shop.contact.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.call_outlined,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          shop.contact,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (items.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: AppText(
                  'This shop had no items when it was saved.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.7,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) => _SavedItemCard(
                  key: ValueKey('saved-item-${items[index].id}'),
                  item: items[index],
                  photos: photos,
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (_) =>
                        _SavedItemSheet(item: items[index], photos: photos),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The saved copy of an item photo, or a placeholder.
class _SavedPhoto extends StatelessWidget {
  const _SavedPhoto({required this.item, required this.photos});

  final ShopProduct item;
  final SavedShopStore photos;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Icon(Icons.inventory_2_outlined, color: AppColors.faint),
      ),
    );
    if (item.imageUrl.trim().isEmpty) {
      return item.imageAsset.trim().isEmpty
          ? placeholder
          : Image.asset(item.imageAsset, fit: BoxFit.contain);
    }
    return FutureBuilder<ImageProvider?>(
      future: photos.photo(item.imageUrl),
      builder: (context, snapshot) {
        final image = snapshot.data;
        if (image == null) return placeholder;
        return Image(
          image: image,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => placeholder,
        );
      },
    );
  }
}

class _SavedItemCard extends StatelessWidget {
  const _SavedItemCard({
    required this.item,
    required this.photos,
    required this.onTap,
    super.key,
  });

  final ShopProduct item;
  final SavedShopStore photos;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inStock = item.isAvailable;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _SavedPhoto(item: item, photos: photos),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatPeso(item.price),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    inStock
                        ? tr('In stock: {count}', {'count': item.quantity})
                        : tr('Out of stock'),
                    style: TextStyle(
                      color: inStock ? AppColors.success : AppColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A saved item in large, for showing at the counter.
class _SavedItemSheet extends StatelessWidget {
  const _SavedItemSheet({required this.item, required this.photos});

  final ShopProduct item;
  final SavedShopStore photos;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('saved-item-sheet'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _SavedPhoto(item: item, photos: photos),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            item.name,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formatPeso(item.price),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.isAvailable
                ? tr('In stock: {count} (when saved)', {'count': item.quantity})
                : tr('Out of stock (when saved)'),
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          if (item.fitsAll || item.motorcycles.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.fitsAll
                  ? tr('Fits all motorcycles')
                  : tr('Fits: {motorcycles}', {
                      'motorcycles': item.motorcycles.join(', '),
                    }),
              style: const TextStyle(color: AppColors.inkSoft, fontSize: 13),
            ),
          ],
          if (item.description.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              item.description,
              style: const TextStyle(
                color: AppColors.inkSoft,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
