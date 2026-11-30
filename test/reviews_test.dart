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
    await customer.save(shopId: _shopId, rating: 5, name: 'Ana');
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
    await tester.enterText(
      find.byKey(const ValueKey('rate-text')),
      'Helpful and fast.',
    );
    await tester.tap(find.byKey(const ValueKey('rate-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('rate-shop-sheet')), findsNothing);
    expect(find.text('Ana (you)'), findsOneWidget);
    expect(find.text('Helpful and fast.'), findsOneWidget);
    expect(find.text('4.0 · 1 review'), findsOneWidget);
    expect(find.text('Edit your review'), findsOneWidget);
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

    await service.save(shopId: _shopId, rating: 5, name: 'Ana');
    await tester.pumpAndSettle();
    expect(find.text('5.0 (1)'), findsOneWidget);
  });
}
