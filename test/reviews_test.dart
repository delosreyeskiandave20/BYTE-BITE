import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/chat.dart';
import 'package:flutter_application_1/data/reviews.dart';
import 'package:flutter_application_1/widgets/shop_reviews.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _shopId = 'shop-owner-uid';

/// A buyer with a guest account and the given chat history.
Future<ReviewService> _buyer({bool hasChatted = false}) async {
  final chats = InMemoryChatBackend();
  final chat = ChatService(chats);
  if (hasChatted) {
    final thread = await chat.startChat(
      shopId: _shopId,
      shopName: 'Moto Shop',
      buyerName: 'Ana',
    );
    await chats.send(
      thread,
      thread.buyerUid,
      'Do you have brake pads?',
      fromSeller: false,
      isNew: true,
    );
  }
  return ReviewService(InMemoryReviewBackend(chats), chat);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the average and count come from all reviews', () {
    final summary = RatingSummary.of(const [
      ShopReview(reviewerUid: 'a', name: 'A', rating: 5),
      ShopReview(reviewerUid: 'b', name: 'B', rating: 4),
      ShopReview(reviewerUid: 'c', name: 'C', rating: 4),
    ]);
    expect(summary.count, 3);
    expect(summary.label, '4.3');
    expect(RatingSummary.of(const []).hasReviews, isFalse);
  });

  test('only a buyer who has messaged the shop can rate it', () async {
    final stranger = await _buyer();
    expect(await stranger.canReview(_shopId), isFalse);
    await expectLater(
      stranger.save(shopId: _shopId, rating: 5, name: 'Ben'),
      throwsA(isA<ReviewException>()),
    );

    final customer = await _buyer(hasChatted: true);
    expect(await customer.canReview(_shopId), isTrue);
    await customer.save(
      shopId: _shopId,
      rating: 4,
      name: 'Ana',
      text: 'Fair price.',
    );
    final reviews = await customer.reviews(_shopId).first;
    expect(reviews.single.rating, 4);
    expect(reviews.single.text, 'Fair price.');

    // One review per buyer: saving again replaces it.
    await customer.save(
      shopId: _shopId,
      rating: 5,
      name: 'Ana',
      text: 'Even better now.',
    );
    expect((await customer.reviews(_shopId).first).single.rating, 5);

    await customer.delete(_shopId);
    expect(await customer.reviews(_shopId).first, isEmpty);
  });

  test('ratings must be 1 to 5 stars with a name', () async {
    final customer = await _buyer(hasChatted: true);
    for (final rating in [0, 6]) {
      await expectLater(
        customer.save(shopId: _shopId, rating: rating, name: 'Ana'),
        throwsA(isA<ReviewException>()),
      );
    }
    await expectLater(
      customer.save(shopId: _shopId, rating: 3, name: '  '),
      throwsA(isA<ReviewException>()),
    );
  });

  Future<void> pumpSection(
    WidgetTester tester,
    ReviewService service, {
    VoidCallback? onMessageShop,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ShopReviewsSection(
              shopId: _shopId,
              shopName: 'Moto Shop',
              service: service,
              onMessageShop: onMessageShop,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('buyers who have not messaged see how to unlock rating', (
    tester,
  ) async {
    final service = await _buyer();
    var messaged = false;
    await pumpSection(tester, service, onMessageShop: () => messaged = true);

    expect(find.byKey(const ValueKey('rate-shop-locked')), findsOneWidget);
    expect(find.byKey(const ValueKey('rate-shop')), findsNothing);
    await tester.tap(find.text('Message'));
    expect(messaged, isTrue);
  });

  testWidgets('a customer rates the shop and sees the new average', (
    tester,
  ) async {
    final service = await _buyer(hasChatted: true);
    await pumpSection(tester, service);

    await tester.tap(find.byKey(const ValueKey('rate-shop')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rate-shop-sheet')), findsOneWidget);

    // Saving without stars asks for them.
    await tester.tap(find.byKey(const ValueKey('rate-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rate-error')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rate-star-4')));
    await tester.enterText(find.byKey(const ValueKey('rate-name')), 'Ana');
    await tester.tap(find.byKey(const ValueKey('rate-save')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Tell others why you gave this rating'),
      findsOneWidget,
    );
    expect(find.text('Why this rating? (required)'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('rate-text')),
      'Helpful and fast.',
    );
    await tester.tap(find.byKey(const ValueKey('rate-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('rate-shop-sheet')), findsNothing);
    expect(find.text('Ana (you)'), findsOneWidget);
    expect(find.text('Helpful and fast.'), findsOneWidget);
    expect(find.text('4.0'), findsOneWidget);
    expect(find.text('1 review'), findsOneWidget);
    expect(find.text('Edit your review'), findsOneWidget);
  });

  testWidgets('a guest sees every rating and comment, with a breakdown', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Four buyers who messaged the shop leave reviews on one shared store.
    final chats = InMemoryChatBackend();
    final reviews = InMemoryReviewBackend(chats);
    for (final (name, stars, text) in [
      ('Ana', 5, 'Complete stock, fair price.'),
      ('Ben', 4, 'Helpful staff.'),
      ('Carlo', 5, 'Fast service.'),
      ('Dina', 2, 'Long wait.'),
    ]) {
      final buyer = InMemoryChatBackend.sharedWith(chats, 'buyer-$name');
      final chat = ChatService(buyer);
      final thread = await chat.startChat(
        shopId: _shopId,
        shopName: 'Moto Shop',
        buyerName: name,
      );
      await buyer.send(
        thread,
        thread.buyerUid,
        'Hi',
        fromSeller: false,
        isNew: true,
      );
      await ReviewService(
        reviews,
        chat,
      ).save(shopId: _shopId, rating: stars, name: name, text: text);
    }
    // A guest who has never messaged anyone.
    final guest = ReviewService(reviews, ChatService(InMemoryChatBackend()));

    await pumpSection(tester, guest);
    expect(find.byKey(const ValueKey('rating-overview')), findsOneWidget);
    expect(find.text('4.0'), findsOneWidget);
    expect(find.text('4 reviews'), findsOneWidget);
    final fiveStars = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('rating-bar-5')),
    );
    expect(fiveStars.value, 0.5);
    // The newest three are shown, then "See all".
    expect(find.byType(CircleAvatar), findsNWidgets(3));
    expect(find.text('See all 4 reviews'), findsOneWidget);
    // The guest can read but must message the shop before rating.
    expect(find.byKey(const ValueKey('rate-shop-locked')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('see-all-reviews')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-reviews-page')), findsOneWidget);
    for (final comment in [
      'Complete stock, fair price.',
      'Helpful staff.',
      'Fast service.',
      'Long wait.',
    ]) {
      expect(find.text(comment), findsOneWidget);
    }
  });

  testWidgets('tapping a shop rating opens its reviews', (tester) async {
    final service = await _buyer(hasChatted: true);
    await service.save(
      shopId: _shopId,
      rating: 5,
      name: 'Ana',
      text: 'Good service',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RatingBadge(
            shopId: _shopId,
            shopName: 'Moto Shop',
            service: service,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-reviews-$_shopId')));
    await tester.pumpAndSettle();
    expect(find.text('Reviews of Moto Shop'), findsOneWidget);
    expect(find.text('Good service'), findsOneWidget);
  });

  test('review times read like "3 days ago"', () {
    final now = DateTime(2026, 11, 30, 12);
    expect(reviewTimeLabel(null, now: now), 'Just now');
    expect(
      reviewTimeLabel(now.subtract(const Duration(minutes: 5)), now: now),
      '5 min ago',
    );
    expect(
      reviewTimeLabel(now.subtract(const Duration(hours: 2)), now: now),
      '2 h ago',
    );
    expect(
      reviewTimeLabel(now.subtract(const Duration(days: 3)), now: now),
      '3 days ago',
    );
    expect(reviewTimeLabel(DateTime(2026, 1, 5), now: now), '5 Jan 2026');
  });

  testWidgets('the rating badge shows the average or "No reviews yet"', (
    tester,
  ) async {
    final service = await _buyer(hasChatted: true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RatingBadge(shopId: _shopId, service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No reviews yet'), findsOneWidget);

    await service.save(
      shopId: _shopId,
      rating: 5,
      name: 'Ana',
      text: 'Quick and friendly.',
    );
    await tester.pumpAndSettle();
    expect(find.text('5.0 (1)'), findsOneWidget);
  });

  test('a review needs a comment saying why', () async {
    final customer = await _buyer(hasChatted: true);
    for (final text in ['', '   ', 'hi']) {
      await expectLater(
        customer.save(shopId: _shopId, rating: 5, name: 'Ana', text: text),
        throwsA(isA<ReviewException>()),
        reason: '"$text"',
      );
    }
    await customer.save(
      shopId: _shopId,
      rating: 5,
      name: 'Ana',
      text: 'Fair price.',
    );
    expect((await customer.reviews(_shopId).first).single.text, 'Fair price.');
  });

  test('older reviews without a comment are hidden and not counted', () async {
    final chats = InMemoryChatBackend();
    final backend = InMemoryReviewBackend(chats);
    final service = ReviewService(backend, ChatService(chats));
    for (final (uid, stars, text) in [
      ('old', 5, ''),
      ('short', 5, 'hi'),
      ('real', 3, 'Okay, a bit pricey.'),
    ]) {
      final buyer = InMemoryChatBackend.sharedWith(chats, uid);
      final thread = await ChatService(buyer)
          .startChat(shopId: _shopId, shopName: 'Moto Shop', buyerName: uid);
      await buyer.send(thread, uid, 'Hello', fromSeller: false, isNew: true);
      // Written straight to the store, like reviews saved before comments
      // were required.
      await backend.save(
        _shopId,
        ShopReview(reviewerUid: uid, name: uid, rating: stars, text: text),
      );
    }
    final shown = await service.reviews(_shopId).first;
    expect(shown.map((review) => review.reviewerUid), ['real']);
    expect(RatingSummary.of(shown).label, '3.0');
  });
}
