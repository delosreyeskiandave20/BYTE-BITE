import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_bootstrap.dart';
import 'chat.dart';

/// One buyer's rating of a shop: 1–5 stars and an optional comment.
///
/// Stored at `shops/{shopId}/reviews/{buyerUid}`, so each buyer has at most
/// one review per shop and can edit it. Firestore rules only accept it from
/// a buyer who has messaged the shop in the app.
class ShopReview {
  const ShopReview({
    required this.reviewerUid,
    required this.name,
    required this.rating,
    this.text = '',
    this.updatedAt,
  });

  static const maxTextLength = 500;

  /// Every review must say why: at least this many characters.
  static const minTextLength = 5;
  static const maxNameLength = 60;

  final String reviewerUid;
  final String name;

  /// 1 to 5 stars.
  final int rating;
  final String text;

  /// Null until the server has saved it.
  final DateTime? updatedAt;

  factory ShopReview.fromMap(String uid, Map<String, dynamic> map) {
    final rating = (map['rating'] as num?)?.toInt() ?? 0;
    final updated = map['updatedAt'];
    return ShopReview(
      reviewerUid: uid,
      name: (map['name'] as String?)?.trim() ?? '',
      rating: rating.clamp(1, 5),
      text: (map['text'] as String?)?.trim() ?? '',
      updatedAt: updated is Timestamp
          ? updated.toDate()
          : updated is DateTime
          ? updated
          : null,
    );
  }
}

/// Average stars and how many reviews.
class RatingSummary {
  const RatingSummary(this.average, this.count);

  factory RatingSummary.of(List<ShopReview> reviews) {
    if (reviews.isEmpty) return empty;
    final total = reviews.fold<int>(
      0,
      (stars, review) => stars + review.rating,
    );
    return RatingSummary(total / reviews.length, reviews.length);
  }

  static const empty = RatingSummary(0, 0);

  final double average;
  final int count;

  bool get hasReviews => count > 0;

  /// "4.6" style.
  String get label => average.toStringAsFixed(1);
}

class ReviewException implements Exception {
  const ReviewException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Where reviews are stored.
abstract class ReviewBackend {
  Stream<List<ShopReview>> reviews(String shopId);

  /// Whether [buyerUid] has a chat with [shopId] (only they may review).
  Future<bool> hasChatted(String shopId, String buyerUid);

  Future<void> save(String shopId, ShopReview review);

  Future<void> delete(String shopId, String buyerUid);
}

class FirestoreReviewBackend implements ReviewBackend {
  FirestoreReviewBackend(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _reviews(String shopId) =>
      _firestore.collection('shops').doc(shopId).collection('reviews');

  @override
  Stream<List<ShopReview>> reviews(String shopId) =>
      _reviews(shopId).snapshots().map(
        (snapshot) =>
            [
              for (final doc in snapshot.docs)
                ShopReview.fromMap(doc.id, doc.data()),
            ]..sort(
              (a, b) => (b.updatedAt ?? DateTime(9999)).compareTo(
                a.updatedAt ?? DateTime(9999),
              ),
            ),
      );

  @override
  Future<bool> hasChatted(String shopId, String buyerUid) async {
    try {
      final doc = await _firestore
          .collection('chats')
          .doc(ChatThread.idFor(shopId, buyerUid))
          .get();
      return doc.exists;
    } on FirebaseException {
      return false;
    }
  }

  @override
  Future<void> save(String shopId, ShopReview review) async {
    try {
      await _reviews(shopId).doc(review.reviewerUid).set({
        'rating': review.rating,
        'name': review.name,
        'text': review.text,
        // Must be the server's time; the rules check it.
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw ReviewException(
        error.code == 'permission-denied'
            ? 'Only buyers who have messaged this shop can rate it.'
            : 'Could not save your review. Check your connection and try '
                  'again.',
      );
    }
  }

  @override
  Future<void> delete(String shopId, String buyerUid) async {
    try {
      await _reviews(shopId).doc(buyerUid).delete();
    } on FirebaseException {
      throw const ReviewException('Could not remove your review.');
    }
  }
}

/// Reviews kept in memory, for tests and previews without Firebase. Uses
/// [chats] to know who has messaged a shop.
class InMemoryReviewBackend implements ReviewBackend {
  InMemoryReviewBackend(this.chats);

  final ChatBackend chats;
  final Map<String, Map<String, ShopReview>> _byShop = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  List<ShopReview> _list(String shopId) =>
      (_byShop[shopId]?.values.toList() ?? <ShopReview>[])..sort(
        (a, b) =>
            (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)),
      );

  @override
  Stream<List<ShopReview>> reviews(String shopId) async* {
    yield _list(shopId);
    yield* _changes.stream.map((_) => _list(shopId));
  }

  @override
  Future<bool> hasChatted(String shopId, String buyerUid) async =>
      await chats.thread(ChatThread.idFor(shopId, buyerUid)).first != null;

  @override
  Future<void> save(String shopId, ShopReview review) async {
    if (shopId == review.reviewerUid) {
      throw const ReviewException('You cannot rate your own shop.');
    }
    if (!await hasChatted(shopId, review.reviewerUid)) {
      throw const ReviewException(
        'Only buyers who have messaged this shop can rate it.',
      );
    }
    (_byShop[shopId] ??= {})[review.reviewerUid] = ShopReview(
      reviewerUid: review.reviewerUid,
      name: review.name,
      rating: review.rating,
      text: review.text,
      updatedAt: DateTime.now(),
    );
    _changes.add(null);
  }

  @override
  Future<void> delete(String shopId, String buyerUid) async {
    _byShop[shopId]?.remove(buyerUid);
    _changes.add(null);
  }
}

/// Shop ratings for buyers: read anyone's, write your own after chatting.
class ReviewService {
  ReviewService(this.backend, this.chat);

  final ReviewBackend backend;

  /// The buyer's guest account (the same one used for chat) and their name.
  final ChatService chat;

  static ReviewService? _shared;

  /// The app-wide service. Reviews are written with the buyer's chat account
  /// (the separate buyer-chat Firebase app), so the rules can see that this
  /// buyer has messaged the shop.
  static ReviewService get shared => _shared ??= _create();

  /// Replaces the shared service, e.g. with in-memory backends in tests.
  static set shared(ReviewService service) => _shared = service;

  static ReviewService _create() {
    final chat = ChatService.shared;
    if (Firebase.apps.isEmpty) {
      return ReviewService(InMemoryReviewBackend(chat.backend), chat);
    }
    final app = FirebaseBootstrap.chatApp;
    final firestore = app == null
        ? FirebaseFirestore.instance
        : FirebaseFirestore.instanceFor(app: app);
    return ReviewService(FirestoreReviewBackend(firestore), chat);
  }

  /// Reviews with a comment. Older star-only reviews are hidden and not
  /// counted in the average.
  Stream<List<ShopReview>> reviews(String shopId) => backend
      .reviews(shopId)
      .map(
        (list) => [
          for (final review in list)
            if (review.text.trim().length >= ShopReview.minTextLength) review,
        ],
      );

  Stream<RatingSummary> summary(String shopId) =>
      reviews(shopId).map(RatingSummary.of);

  /// This device's buyer UID, or null if they have never chatted.
  String? get buyerUid => chat.backend.currentUid;

  /// Whether this buyer may rate [shopId]: they have messaged it.
  Future<bool> canReview(String shopId) async {
    final uid = buyerUid;
    if (uid == null || uid == shopId) return false;
    return backend.hasChatted(shopId, uid);
  }

  Future<void> save({
    required String shopId,
    required int rating,
    required String name,
    String text = '',
  }) async {
    final uid = buyerUid;
    if (uid == null) {
      throw const ReviewException(
        'Message this shop first, then you can rate it.',
      );
    }
    final trimmedName = name.trim();
    if (rating < 1 || rating > 5) {
      throw const ReviewException('Choose 1 to 5 stars.');
    }
    if (trimmedName.isEmpty || trimmedName.length > ShopReview.maxNameLength) {
      throw const ReviewException('Enter your name (up to 60 letters).');
    }
    final trimmedText = text.trim();
    if (trimmedText.length < ShopReview.minTextLength) {
      throw const ReviewException(
        'Tell others why you gave this rating (at least 5 characters).',
      );
    }
    if (trimmedText.length > ShopReview.maxTextLength) {
      throw const ReviewException('Keep the review under 500 characters.');
    }
    await backend.save(
      shopId,
      ShopReview(
        reviewerUid: uid,
        name: trimmedName,
        rating: rating,
        text: trimmedText,
      ),
    );
    await chat.saveBuyerName(trimmedName);
  }

  Future<void> delete(String shopId) async {
    final uid = buyerUid;
    if (uid == null) return;
    await backend.delete(shopId, uid);
  }
}
