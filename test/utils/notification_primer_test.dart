import 'package:flutter_test/flutter_test.dart';
import 'package:changayi/utils/notification_primer.dart';

class _FakeStore implements NotificationPromptStore {
  String? value;
  _FakeStore([this.value]);

  @override
  Future<String?> getNotificationPrompt() async => value;

  @override
  Future<void> setNotificationPrompt(String v) async => value = v;
}

void main() {
  final day0 = DateTime(2026, 7, 17, 9);

  NotificationPrimer primerAt(DateTime now, _FakeStore store) =>
      NotificationPrimer(store: store, clock: () => now);

  test('first launch stays quiet and marks the launch', () async {
    final store = _FakeStore();
    final primer = primerAt(day0, store);

    expect(await primer.decide(), NotificationPrimeDecision.stayQuiet);
    expect(store.value, isNotNull);
  });

  test('second launch offers the priming sheet', () async {
    final store = _FakeStore();
    await primerAt(day0, store).decide();

    expect(
      await primerAt(day0.add(const Duration(days: 1)), store).decide(),
      NotificationPrimeDecision.offer,
    );
  });

  test('after accept, every launch schedules', () async {
    final store = _FakeStore();
    final primer = primerAt(day0, store);
    await primer.accept();

    expect(await primer.decide(), NotificationPrimeDecision.schedule);
    expect(await primer.decide(), NotificationPrimeDecision.schedule);
  });

  test('decline suppresses the offer during the cooldown', () async {
    final store = _FakeStore();
    await primerAt(day0, store).decide();
    await primerAt(day0, store).decline();

    final within = day0.add(const Duration(days: 3));
    expect(
      await primerAt(within, store).decide(),
      NotificationPrimeDecision.stayQuiet,
    );
  });

  test('decline re-offers once the cooldown has passed', () async {
    final store = _FakeStore();
    await primerAt(day0, store).decline();

    final after = day0.add(NotificationPrimer.declineCooldown);
    expect(
      await primerAt(after, store).decide(),
      NotificationPrimeDecision.offer,
    );
  });

  test('a corrupt declined value fails open to offering', () async {
    final store = _FakeStore('declined@not-a-date');

    expect(
      await primerAt(day0, store).decide(),
      NotificationPrimeDecision.offer,
    );
  });
}
