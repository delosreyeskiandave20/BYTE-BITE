import 'package:flutter/material.dart';

import '../data/reviews.dart';
import '../theme/app_theme.dart';
import '../l10n/app_text.dart';

const _starColor = Color(0xFFF2A516);

/// "★ 4.6 (12)" for a shop, or "No reviews yet".
class RatingBadge extends StatelessWidget {
  const RatingBadge({
    required this.shopId,
    this.shopName,
    this.onDark = false,
    this.service,
    super.key,
  });

  final String shopId;

  /// When given, tapping the badge opens this shop's reviews.
  final String? shopName;

  /// White text, for the shop page's photo header.
  final bool onDark;
  final ReviewService? service;

  @override
  Widget build(BuildContext context) {
    final reviews = service ?? ReviewService.shared;
    final textColor = onDark ? Colors.white : AppColors.inkSoft;
    final mutedColor = onDark ? Colors.white70 : AppColors.muted;
    return StreamBuilder<RatingSummary>(
      stream: reviews.summary(shopId),
      builder: (context, snapshot) {
        final summary = snapshot.data ?? RatingSummary.empty;
        final badge = Row(
          key: ValueKey('rating-badge-$shopId'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              summary.hasReviews
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              size: 16,
              color: summary.hasReviews ? _starColor : mutedColor,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                summary.hasReviews
                    ? '${summary.label} (${summary.count})'
                    : tr('No reviews yet'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: summary.hasReviews ? textColor : mutedColor,
                  fontSize: 13,
                  fontWeight: summary.hasReviews
                      ? FontWeight.w800
                      : FontWeight.w500,
                  decoration: shopName != null && summary.hasReviews
                      ? TextDecoration.underline
                      : null,
                  decorationColor: textColor,
                ),
              ),
            ),
          ],
        );
        final name = shopName;
        if (name == null) return badge;
        return Semantics(
          button: true,
          label: tr('See reviews'),
          child: InkWell(
            key: ValueKey('open-reviews-$shopId'),
            borderRadius: BorderRadius.circular(8),
            onTap: () => openShopReviews(
              context,
              shopId: shopId,
              shopName: name,
              service: service,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: badge,
            ),
          ),
        );
      },
    );
  }
}

/// Stars, read-only.
class StarRow extends StatelessWidget {
  const StarRow({required this.rating, this.size = 16, super.key});

  final int rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: i <= rating ? _starColor : AppColors.lineStrong,
          ),
      ],
    );
  }
}

/// Opens every rating and comment for a shop. Anyone can read them, guests
/// included; only buyers who have messaged the shop can post.
Future<void> openShopReviews(
  BuildContext context, {
  required String shopId,
  required String shopName,
  VoidCallback? onMessageShop,
  ReviewService? service,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ShopReviewsPage(
        shopId: shopId,
        shopName: shopName,
        onMessageShop: onMessageShop,
        service: service,
      ),
    ),
  );
}

/// Full screen: the average, the 5★–1★ breakdown and every review.
class ShopReviewsPage extends StatelessWidget {
  const ShopReviewsPage({
    required this.shopId,
    required this.shopName,
    this.onMessageShop,
    this.service,
    super.key,
  });

  final String shopId;
  final String shopName;
  final VoidCallback? onMessageShop;
  final ReviewService? service;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        title: Text(
          tr('Reviews of {shop}', {'shop': shopName}),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        key: const ValueKey('shop-reviews-page'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          ShopReviewsSection(
            shopId: shopId,
            shopName: shopName,
            onMessageShop: onMessageShop,
            service: service,
            maxShown: null,
          ),
        ],
      ),
    );
  }
}

/// The Reviews part of a shop page: the average, how many of each star, the
/// newest comments, and a button to rate the shop (only for buyers who have
/// messaged it). Everyone can read it.
class ShopReviewsSection extends StatelessWidget {
  const ShopReviewsSection({
    required this.shopId,
    required this.shopName,
    this.onMessageShop,
    this.service,
    this.maxShown = 3,
    super.key,
  });

  final String shopId;
  final String shopName;

  /// Opens the chat with this shop; shown to buyers who cannot rate yet.
  final VoidCallback? onMessageShop;
  final ReviewService? service;

  /// How many reviews to list before "See all"; null lists every review.
  final int? maxShown;

  @override
  Widget build(BuildContext context) {
    final reviews = service ?? ReviewService.shared;
    return StreamBuilder<List<ShopReview>>(
      stream: reviews.reviews(shopId),
      builder: (context, snapshot) {
        final list = snapshot.data ?? const <ShopReview>[];
        final summary = RatingSummary.of(list);
        final mine = list
            .where((review) => review.reviewerUid == reviews.buyerUid)
            .firstOrNull;
        final limit = maxShown;
        final shown = limit == null ? list : list.take(limit).toList();
        return Container(
          key: const ValueKey('shop-reviews'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText(
                'Ratings & reviews',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              if (summary.hasReviews)
                _RatingOverview(reviews: list, summary: summary)
              else
                const AppText(
                  'No reviews yet. Buyers who message this shop can rate it.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              const SizedBox(height: 12),
              _RateButton(
                shopId: shopId,
                shopName: shopName,
                existing: mine,
                service: reviews,
                onMessageShop: onMessageShop,
              ),
              for (final review in shown) ...[
                const Divider(height: 24),
                _ReviewTile(
                  review: review,
                  isMine: review.reviewerUid == reviews.buyerUid,
                ),
              ],
              if (limit != null && list.length > limit) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    key: const ValueKey('see-all-reviews'),
                    onPressed: () => openShopReviews(
                      context,
                      shopId: shopId,
                      shopName: shopName,
                      onMessageShop: onMessageShop,
                      service: service,
                    ),
                    child: Text(
                      tr('See all {count} reviews', {'count': list.length}),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Big average with stars, and a bar for each star level.
class _RatingOverview extends StatelessWidget {
  const _RatingOverview({required this.reviews, required this.summary});

  final List<ShopReview> reviews;
  final RatingSummary summary;

  @override
  Widget build(BuildContext context) {
    final counts = {
      for (var stars = 1; stars <= 5; stars++)
        stars: reviews.where((review) => review.rating == stars).length,
    };
    return Row(
      key: const ValueKey('rating-overview'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          children: [
            Text(
              summary.label,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 40,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            StarRow(rating: summary.average.round(), size: 15),
            const SizedBox(height: 2),
            Text(
              tr(summary.count == 1 ? '{count} review' : '{count} reviews', {
                'count': summary.count,
              }),
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: [
              for (var stars = 5; stars >= 1; stars--)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 14,
                        child: Text(
                          '$stars',
                          style: const TextStyle(
                            color: AppColors.inkSoft,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.star_rounded,
                        size: 12,
                        color: _starColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            key: ValueKey('rating-bar-$stars'),
                            value: counts[stars]! / reviews.length,
                            minHeight: 7,
                            color: _starColor,
                            backgroundColor: AppColors.line,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 22,
                        child: Text(
                          '${counts[stars]}',
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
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
  }
}

/// "Just now", "5 min ago", "3 days ago", or a date.
String reviewTimeLabel(DateTime? time, {DateTime? now}) {
  if (time == null) return tr('Just now');
  final ago = (now ?? DateTime.now()).difference(time);
  if (ago.inMinutes < 1) return tr('Just now');
  if (ago.inHours < 1) return tr('{count} min ago', {'count': ago.inMinutes});
  if (ago.inDays < 1) return tr('{count} h ago', {'count': ago.inHours});
  if (ago.inDays < 30) {
    return tr(ago.inDays == 1 ? '{count} day ago' : '{count} days ago', {
      'count': ago.inDays,
    });
  }
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${time.day} ${months[time.month - 1]} ${time.year}';
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review, required this.isMine});

  final ShopReview review;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final initial = review.name.isEmpty
        ? '?'
        : review.name.characters.first.toUpperCase();
    return Row(
      key: ValueKey('review-${review.reviewerUid}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: AppColors.primarySoft,
          child: Text(
            initial,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isMine ? '${review.name} ${tr('(you)')}' : review.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  StarRow(rating: review.rating, size: 14),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      reviewTimeLabel(review.updatedAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              if (review.text.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  review.text,
                  style: const TextStyle(
                    color: AppColors.inkSoft,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// "Rate this shop" / "Edit your review", or, for buyers who have not
/// messaged the shop, a hint with a Message button.
class _RateButton extends StatefulWidget {
  const _RateButton({
    required this.shopId,
    required this.shopName,
    required this.existing,
    required this.service,
    required this.onMessageShop,
  });

  final String shopId;
  final String shopName;
  final ShopReview? existing;
  final ReviewService service;
  final VoidCallback? onMessageShop;

  @override
  State<_RateButton> createState() => _RateButtonState();
}

class _RateButtonState extends State<_RateButton> {
  late Future<bool> _canReview = widget.service.canReview(widget.shopId);

  @override
  void didUpdateWidget(covariant _RateButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Re-check after the buyer comes back from messaging the shop.
    if (oldWidget.existing != widget.existing) {
      _canReview = widget.service.canReview(widget.shopId);
    }
  }

  Future<void> _rate() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RateShopSheet(
        shopId: widget.shopId,
        shopName: widget.shopName,
        existing: widget.existing,
        service: widget.service,
      ),
    );
  }

  Future<void> _message() async {
    widget.onMessageShop?.call();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _canReview,
      builder: (context, snapshot) {
        if (snapshot.data == true || widget.existing != null) {
          return FilledButton.tonalIcon(
            key: const ValueKey('rate-shop'),
            onPressed: _rate,
            icon: const Icon(Icons.star_rate_rounded, size: 18),
            label: Text(
              widget.existing == null
                  ? tr('Rate this shop')
                  : tr('Edit your review'),
            ),
          );
        }
        return Row(
          key: const ValueKey('rate-shop-locked'),
          children: [
            const Expanded(
              child: AppText(
                'Message this shop first, then you can rate it.',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ),
            if (widget.onMessageShop != null)
              TextButton.icon(
                onPressed: () async {
                  await _message();
                  if (mounted) {
                    final canReview = widget.service.canReview(widget.shopId);
                    setState(() {
                      _canReview = canReview;
                    });
                  }
                },
                icon: const Icon(Icons.chat_bubble_outline, size: 16),
                label: const AppText('Message'),
              ),
          ],
        );
      },
    );
  }
}

/// Pick 1–5 stars, add a comment, and save (or remove) your review.
class RateShopSheet extends StatefulWidget {
  const RateShopSheet({
    required this.shopId,
    required this.shopName,
    required this.service,
    this.existing,
    super.key,
  });

  final String shopId;
  final String shopName;
  final ShopReview? existing;
  final ReviewService service;

  @override
  State<RateShopSheet> createState() => _RateShopSheetState();
}

class _RateShopSheetState extends State<RateShopSheet> {
  late int _rating = widget.existing?.rating ?? 0;
  late final _text = TextEditingController(text: widget.existing?.text ?? '');
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (_name.text.isEmpty) {
      widget.service.chat.savedBuyerName().then((name) {
        if (mounted && name != null && _name.text.isEmpty) {
          _name.text = name;
        }
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_rating == 0) {
      setState(() => _error = tr('Tap the stars to choose a rating.'));
      return;
    }
    if (_text.text.trim().length < ShopReview.minTextLength) {
      setState(
        () => _error = tr(
          'Tell others why you gave this rating (at least 5 characters).',
        ),
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.service.save(
        shopId: widget.shopId,
        rating: _rating,
        name: _name.text,
        text: _text.text,
      );
      if (mounted) Navigator.of(context).pop();
    } on ReviewException catch (error) {
      setState(() => _error = tr(error.message));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove() async {
    setState(() => _saving = true);
    try {
      await widget.service.delete(widget.shopId);
      if (mounted) Navigator.of(context).pop();
    } on ReviewException catch (error) {
      setState(() => _error = tr(error.message));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          key: const ValueKey('rate-shop-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Rate {shop}', {'shop': widget.shopName}),
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    key: ValueKey('rate-star-$i'),
                    tooltip: '$i ${i == 1 ? 'star' : 'stars'}',
                    iconSize: 38,
                    onPressed: _saving
                        ? null
                        : () => setState(() => _rating = i),
                    icon: Icon(
                      i <= _rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: i <= _rating ? _starColor : AppColors.lineStrong,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('rate-name'),
              controller: _name,
              maxLength: ShopReview.maxNameLength,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: tr('Your name'),
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('rate-text'),
              controller: _text,
              maxLength: ShopReview.maxTextLength,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: tr('Why this rating? (required)'),
                hintText: tr('How was the service, price and parts?'),
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(
                _error!,
                key: const ValueKey('rate-error'),
                style: const TextStyle(color: AppColors.danger, fontSize: 13),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (widget.existing != null)
                  TextButton(
                    key: const ValueKey('rate-remove'),
                    onPressed: _saving ? null : _remove,
                    child: const AppText('Remove'),
                  ),
                const Spacer(),
                FilledButton(
                  key: const ValueKey('rate-save'),
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? tr('Saving…') : tr('Post review')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
