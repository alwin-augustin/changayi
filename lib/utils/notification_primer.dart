/// The small persistence seam the primer needs. Implemented by
/// PreferencesDao so this stays independent of Drift, mirroring
/// ThemePreferenceStore.
abstract interface class NotificationPromptStore {
  Future<String?> getNotificationPrompt();
  Future<void> setNotificationPrompt(String value);
}

enum NotificationPrimeDecision {
  /// Say nothing this launch.
  stayQuiet,

  /// Show the in-app priming sheet.
  offer,

  /// The user already said yes — (re)schedule the daily notification.
  schedule,
}

/// Decides when the app may bring up notifications at all.
///
/// The OS permission dialog is effectively one-shot on Android 13+, so it
/// must never fire cold. The first launch is left entirely quiet — the
/// first observation lands undisturbed. From the second launch on we show
/// an in-app sheet first, and only an explicit "വേണം" triggers the OS
/// dialog. "ഇപ്പോൾ വേണ്ട" costs nothing and is re-offered after a cooldown.
class NotificationPrimer {
  static const _launched = 'launched';
  static const _accepted = 'accepted';
  static const _declinedPrefix = 'declined@';
  static const declineCooldown = Duration(days: 7);

  final NotificationPromptStore _store;
  final DateTime Function() _clock;

  NotificationPrimer({
    required NotificationPromptStore store,
    DateTime Function()? clock,
  })  : _store = store,
        _clock = clock ?? DateTime.now;

  Future<NotificationPrimeDecision> decide() async {
    final state = await _store.getNotificationPrompt();
    if (state == _accepted) return NotificationPrimeDecision.schedule;
    if (state == null) {
      await _store.setNotificationPrompt(_launched);
      return NotificationPrimeDecision.stayQuiet;
    }
    if (state.startsWith(_declinedPrefix)) {
      final declinedAt =
          DateTime.tryParse(state.substring(_declinedPrefix.length));
      if (declinedAt != null &&
          _clock().difference(declinedAt) < declineCooldown) {
        return NotificationPrimeDecision.stayQuiet;
      }
    }
    return NotificationPrimeDecision.offer;
  }

  /// Recorded before the OS dialog fires: whatever the OS answer is, the
  /// in-app question is settled and never asked again.
  Future<void> accept() => _store.setNotificationPrompt(_accepted);

  Future<void> decline() => _store
      .setNotificationPrompt('$_declinedPrefix${_clock().toIso8601String()}');
}
