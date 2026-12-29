import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/features/review/review_cubit.dart';

import 'support.dart';

Future<ReviewCubit> used(int days, FakeReview review, [Store? store]) async {
  final c = ReviewCubit(store ?? MemoryStore(), review);
  for (var i = 1; i <= days; i++) {
    await c.used('2027-01-${'$i'.padLeft(2, '0')}');
  }
  return c;
}

void main() {
  test('a day counts once', () async {
    final c = await used(1, FakeReview());
    await c.used('2027-01-01');
    expect(c.state.days, 1);
  });

  test('not asked before the tenth day', () async {
    final review = FakeReview();
    final c = await used(9, review);
    await c.offer(resting: false);
    expect(review.asked, 0);
    await c.used('2027-01-10');
    await c.offer(resting: false);
    expect(review.asked, 1);
  });

  test('asked once, also after a restart', () async {
    final review = FakeReview(), store = MemoryStore();
    final c = await used(10, review, store);
    await c.offer(resting: false);
    await c.offer(resting: false);
    final again = ReviewCubit(store, review);
    await again.used('2027-02-01');
    await again.offer(resting: false);
    expect(review.asked, 1);
    expect(again.state.days, 11);
  });

  test('never in a pause', () async {
    final review = FakeReview();
    final c = await used(12, review);
    await c.offer(resting: true);
    expect(review.asked, 0);
    expect(c.state.asked, isFalse);
  });

  test('a phone without a rating box is asked again later', () async {
    final review = FakeReview(can: false);
    final c = await used(10, review);
    await c.offer(resting: false);
    expect(c.state.asked, isFalse);
  });
}
