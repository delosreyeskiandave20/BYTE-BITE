import 'package:flutter/material.dart';

import '../data/reviews.dart';
import '../theme/app_theme.dart';
import '../l10n/app_text.dart';

const _starColor = Color(0xFFF2A516);

/// "★ 4.6 (12)" for a shop, or "No reviews yet".
class RatingBadge extends StatelessWidget {
  const RatingBadge({
    required this.shopId,
    this.onDark = false,
    this.service,
    super.key,
  });

  final String shopId;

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
        return Row(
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
                ),
              ),
            ),
          ],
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

/// The Reviews part of a shop page: the average, every review, and a button
/// to rate the shop (only for buyers who have messaged it).
class ShopReviewsSection extends StatelessWidget {
  const ShopReviewsSection({
    required this.shopId,
    required this.shopName,
    this.onMessageShop,
    this.service,
    super.key,
  });

  final String shopId;
  final String shopName;

  /// Opens the chat with this shop; shown to buyers who cannot rate yet.
  final VoidCallback? onMessageShop;
  final ReviewService? service;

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
                'Reviews',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (summary.hasReviews) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    StarRow(rating: summary.average.round()),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${summary.label} · ${tr(summary.count == 1 ? '{count} review' : '{count} reviews', {'count': summary.count})}',
                        style: const TextStyle(
                          color: AppColors.inkSoft,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              _RateButton(
                shopId: shopId,
                shopName: shopName,
                existing: mine,
                service: reviews,
                onMessageShop: onMessageShop,
              ),
              if (list.isEmpty) ...[
                const SizedBox(height: 10),
                const AppText(
                  'No reviews yet. Buyers who message this shop can rate it.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
              for (final review in list) ...[
                const Divider(height: 22),
                _ReviewTile(
                  review: review,
                  isMine: review.reviewerUid == reviews.buyerUid,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review, required this.isMine});

  final ShopReview review;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey('review-${review.reviewerUid}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                isMine ? '${review.name} ${tr('(you)')}' : review.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            StarRow(rating: review.rating, size: 14),
          ],
        ),
        if (review.text.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            review.text,
            style: const TextStyle(
              color: AppColors.inkSoft,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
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
      setState(() => _error = error.message);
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
      setState(() => _error = error.message);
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
                labelText: tr('Your review (optional)'),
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
