import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/observation.dart';
import '../models/saved_stone.dart';
import '../models/note.dart';
import '../data/content_sync.dart';
import '../data/write_queue.dart';
import '../repositories/app_repository.dart';
import '../time_index/time_index_builder.dart';
import '../time_index/time_index_model.dart';
import '../utils/analytics_service.dart';
import '../utils/home_widget_service.dart';

class AppStateController extends ChangeNotifier {
  final AppRepository _repository;
  final DateTime Function() _clock;
  final ContentSyncService? _syncService;
  final AnalyticsService _analytics;

  List<Observation> _observations = const [];
  List<SavedStoneWithObservation> _savedStones = [];
  List<Note> _notes = [];
  Set<String> _savedObservationIds = <String>{};

  List<SavedStoneWithObservation> _savedStonesView = const [];
  List<Note> _notesView = const [];

  bool _isLoading = true;
  String? _errorMessage;

  // Memoized Time Index projections. Rebuilt lazily after any mutation
  // publishes a new list — grouping over the resident lists is cheap, but
  // there is no reason to pay it while the trail is closed.
  List<TimeIndexYear> _notesTimeIndex = const [];
  bool _notesTimeIndexDirty = true;
  List<TimeIndexYear> _stonesTimeIndex = const [];
  bool _stonesTimeIndexDirty = true;

  // Cached index of today's observation. Invalidated when the day changes.
  int? _cachedObsIndex;
  String? _cachedObsDate;

  final WriteQueue _stoneWrites = WriteQueue();
  final WriteQueue _noteWrites = WriteQueue();

  Timer? _retryTimer;
  bool _disposed = false;
  bool _syncRetried = false;

  AppStateController({
    required AppRepository repository,
    DateTime Function()? clock,
    ContentSyncService? syncService,
    AnalyticsService analytics = const NoOpAnalyticsService(),
  })  : _repository = repository,
        _clock = clock ?? DateTime.now,
        _syncService = syncService,
        _analytics = analytics {
    _init();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _disposed = true;
    super.dispose();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Exposed so widgets deep in the tree (the share sheet, reached from a
  /// saved stone) can log without every screen threading the service down.
  AnalyticsService get analytics => _analytics;
  List<SavedStoneWithObservation> get savedStones => _savedStonesView;
  List<Note> get notes => _notesView;

  /// Past Notes as a year → month → day trail. Derived, never persisted;
  /// only days containing entries appear.
  List<TimeIndexYear> get notesTimeIndex {
    if (_notesTimeIndexDirty) {
      _notesTimeIndex = TimeIndexBuilder.fromNotes(_notes);
      _notesTimeIndexDirty = false;
    }
    return _notesTimeIndex;
  }

  /// Same projection for saved Kallukal stones.
  List<TimeIndexYear> get stonesTimeIndex {
    if (_stonesTimeIndexDirty) {
      _stonesTimeIndex = TimeIndexBuilder.fromStones(_savedStones);
      _stonesTimeIndexDirty = false;
    }
    return _stonesTimeIndex;
  }

  Observation? get currentObservation {
    if (_observations.isEmpty) return null;
    return _observations[_resolveObservationIndex()];
  }

  /// Resolves the observation for any calendar [date] using the exact same
  /// publish-date lookup and deterministic rotation fallback as today's view.
  Observation? observationForDate(DateTime date) {
    if (_observations.isEmpty) return null;
    return _observations[_resolveObservationIndexForDate(date)];
  }

  Observation? observationById(String id) {
    for (final obs in _observations) {
      if (obs.id == id) return obs;
    }
    return null;
  }

  List<Note> notesForObservation(String observationId) {
    return _notes
        .where((n) => n.observationId == observationId)
        .toList(growable: false);
  }

  bool get isCurrentSaved {
    final obs = currentObservation;
    if (obs == null) return false;
    return _savedObservationIds.contains(obs.id);
  }

  void _updateHomeWidget() {
    final obs = currentObservation;
    if (obs != null) {
      unawaited(HomeWidgetService.update(observation: obs));
    }
  }

  /// Invalidates today's cached observation after the app returns from the
  /// background. Android commonly keeps the process alive overnight, so this
  /// is what makes a tapped morning notification open the new day's text.
  bool refreshForCurrentDay() {
    final today = Observation.formatDate(_clock());
    // Resume is also the sync trigger — the service's own throttle keeps
    // this cheap when the app bounces in and out of the foreground.
    unawaited(_runSync());
    if (_cachedObsDate == today) {
      _updateHomeWidget();
      return false;
    }

    _cachedObsIndex = null;
    _cachedObsDate = null;
    _updateHomeWidget();
    if (!_disposed) notifyListeners();
    return true;
  }

  int _resolveObservationIndex() {
    final now = _clock();
    final today = Observation.formatDate(now);
    if (_cachedObsIndex != null && _cachedObsDate == today) {
      return _cachedObsIndex!;
    }

    final index = _resolveObservationIndexForDate(now);
    _cachedObsIndex = index;
    _cachedObsDate = today;
    return index;
  }

  int _resolveObservationIndexForDate(DateTime date) {
    final key = Observation.formatDate(date);
    final index = _observations.indexWhere((obs) => obs.publishDate == key);
    if (index != -1) return index;

    // Deterministic rotation when [date] is outside the bundled range.
    final firstDate = DateTime.parse(_observations.first.publishDate);
    final daysSinceEpoch =
        DateTime(date.year, date.month, date.day).difference(firstDate).inDays;
    final len = _observations.length;
    return ((daysSinceEpoch % len) + len) % len;
  }

  Future<void> _init() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final observations =
          List<Observation>.of(await _repository.getObservations())
            ..sort((a, b) => a.publishDate.compareTo(b.publishDate));
      _observations = observations;

      _savedStones = List.of(await _repository.getSavedStones());
      _savedObservationIds = _savedStones
          .map((stone) => stone.stone.observationId)
          .toSet();
      _savedStonesView = UnmodifiableListView(_savedStones);

      _notes = List.of(await _repository.getNotes());
      _notesView = UnmodifiableListView(_notes);
    } catch (e, st) {
      if (kDebugMode) debugPrint('AppStateController init failed: $e\n$st');
      _errorMessage = 'പ്രശ്നം സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.';
    }

    _isLoading = false;
    // This notify runs after awaits; guard against a dispose that happened
    // mid-load (hot-reload / test teardown) so we don't notify a dead notifier.
    if (_disposed) return;
    _updateHomeWidget();
    notifyListeners();

    // Local DB is already on screen; sync is fire-and-forget behind it.
    unawaited(_runSync());
  }

  /// Best-effort remote content sync. Never blocks UI, never surfaces errors:
  /// a changed feed reloads observations in place, a failure gets exactly one
  /// retry 30 s later ([forceRetry] bypasses the throttle for it), then the
  /// app gives up silently until the next eligible launch/resume.
  Future<void> _runSync({bool forceRetry = false}) async {
    final sync = _syncService;
    if (sync == null) return;

    final result = await sync.sync(force: forceRetry);
    if (result == null) return; // throttled — not a real attempt

    _analytics.contentSync(
      result: switch (result.status) {
        SyncStatus.changed => 'changed',
        SyncStatus.notModified => 'not_modified',
        SyncStatus.failed => 'failed',
      },
      entryCount: result.entryCount,
    );

    if (result.status == SyncStatus.changed) {
      await _reloadObservations();
    } else if (result.status == SyncStatus.failed && !_syncRetried) {
      _syncRetried = true;
      _retryTimer?.cancel();
      _retryTimer = Timer(const Duration(seconds: 30), () {
        _retryTimer = null;
        if (!_disposed) unawaited(_runSync(forceRetry: true));
      });
    }
  }

  Future<void> _reloadObservations() async {
    try {
      final observations =
          List<Observation>.of(await _repository.getObservations())
            ..sort((a, b) => a.publishDate.compareTo(b.publishDate));
      _observations = observations;
      _cachedObsIndex = null;
      _cachedObsDate = null;
      if (!_disposed) notifyListeners();
    } catch (e, st) {
      _logWriteFailure('reloadObservations', e, st);
    }
  }

  void _publishStones() {
    _savedStonesView = UnmodifiableListView(_savedStones);
    _stonesTimeIndexDirty = true;
    if (!_disposed) notifyListeners();
  }

  void _publishNotes() {
    _notesView = UnmodifiableListView(_notes);
    _notesTimeIndexDirty = true;
    if (!_disposed) notifyListeners();
  }

  void _logWriteFailure(String operation, Object error, StackTrace stackTrace) {
    if (kDebugMode) debugPrint('$operation failed: $error\n$stackTrace');
  }

  Future<void> toggleSave() async {
    final obs = currentObservation;
    if (obs == null) return;

    final isSaved = _savedObservationIds.contains(obs.id);

    if (isSaved) {
      _analytics.stoneRemoved(category: obs.category);
      final index = _savedStones.indexWhere((s) => s.id == obs.id);
      final removed = index == -1 ? null : _savedStones.removeAt(index);
      _savedObservationIds.remove(obs.id);
      _publishStones();

      await _stoneWrites.chain(() async {
        try {
          await _repository.removeStone(obs.id);
        } catch (e, st) {
          _logWriteFailure('removeStone', e, st);
          if (removed != null && !_savedObservationIds.contains(obs.id)) {
            _savedStones.insert(index.clamp(0, _savedStones.length), removed);
            _savedObservationIds.add(obs.id);
            _publishStones();
          }
        }
      });
    } else {
      _analytics.stoneSaved(category: obs.category);
      final pair = SavedStoneWithObservation(
        stone: SavedStone(observationId: obs.id, savedAt: DateTime.now()),
        observation: obs,
      );
      _savedStones.insert(0, pair);
      _savedObservationIds.add(obs.id);
      _publishStones();

      await _stoneWrites.chain(() async {
        try {
          await _repository.saveStone(obs.id);
        } catch (e, st) {
          _logWriteFailure('saveStone', e, st);
          _savedStones.removeWhere((stone) => identical(stone, pair));
          if (!_savedStones.any((stone) => stone.id == obs.id)) {
            _savedObservationIds.remove(obs.id);
          }
          _publishStones();
        }
      });
    }
  }

  Future<void> removeSavedStone(String id) async {
    final index = _savedStones.indexWhere((stone) => stone.id == id);
    final removed = index == -1 ? null : _savedStones.removeAt(index);
    if (removed != null) {
      _analytics.stoneRemoved(category: removed.observation.category);
    }
    _savedObservationIds.remove(id);
    _publishStones();

    await _stoneWrites.chain(() async {
      try {
        await _repository.removeStone(id);
      } catch (e, st) {
        _logWriteFailure('removeStone', e, st);
        if (removed != null && !_savedObservationIds.contains(id)) {
          _savedStones.insert(index.clamp(0, _savedStones.length), removed);
          _savedObservationIds.add(id);
          _publishStones();
        }
      }
    });
  }

  Future<void> restoreSavedStone(SavedStoneWithObservation stone,
      {int at = 0}) async {
    if (_savedObservationIds.contains(stone.id)) {
      return;
    }
    final index = at.clamp(0, _savedStones.length);
    _savedStones.insert(index, stone);
    _savedObservationIds.add(stone.id);
    _publishStones();

    await _stoneWrites.chain(() async {
      try {
        await _repository.restoreStone(stone.stone);
      } catch (e, st) {
        _logWriteFailure('restoreStone', e, st);
        _savedStones.removeWhere((saved) => identical(saved, stone));
        if (!_savedStones.any((saved) => saved.id == stone.id)) {
          _savedObservationIds.remove(stone.id);
        }
        _publishStones();
      }
    });
  }

  Future<void> addNote(Note note) async {
    _analytics.noteCreated(linkedToObservation: note.observationId != null);
    _notes.insert(0, note);
    _publishNotes();

    await _noteWrites.chain(() async {
      try {
        await _repository.addNote(note);
      } catch (e, st) {
        _logWriteFailure('addNote', e, st);
        _notes.removeWhere((existing) => identical(existing, note));
        _publishNotes();
      }
    });
  }

  Future<void> updateNote(Note updated) async {
    final index = _notes.indexWhere((note) => note.id == updated.id);
    if (index == -1) return;
    final previous = _notes[index];
    _notes[index] = updated;
    _publishNotes();

    await _noteWrites.chain(() async {
      try {
        await _repository.addNote(updated);
      } catch (e, st) {
        _logWriteFailure('updateNote', e, st);
        final currentIndex = _notes.indexWhere((note) => note.id == updated.id);
        if (currentIndex != -1 && identical(_notes[currentIndex], updated)) {
          _notes[currentIndex] = previous;
          _publishNotes();
        }
      }
    });
  }

  Future<void> removeNote(String id) async {
    final index = _notes.indexWhere((note) => note.id == id);
    final removed = index == -1 ? null : _notes.removeAt(index);
    if (removed != null) _analytics.noteDeleted();
    _publishNotes();

    await _noteWrites.chain(() async {
      try {
        await _repository.removeNote(id);
      } catch (e, st) {
        _logWriteFailure('removeNote', e, st);
        if (removed != null && !_notes.any((note) => note.id == id)) {
          _notes.insert(index.clamp(0, _notes.length), removed);
          _publishNotes();
        }
      }
    });
  }

  Future<void> restoreNote(Note note, {int at = 0}) async {
    if (_notes.any((existing) => existing.id == note.id)) return;

    final index = at.clamp(0, _notes.length);
    _notes.insert(index, note);
    _publishNotes();

    await _noteWrites.chain(() async {
      try {
        await _repository.addNote(note);
      } catch (e, st) {
        _logWriteFailure('restoreNote', e, st);
        _notes.removeWhere((existing) => identical(existing, note));
        _publishNotes();
      }
    });
  }
}

class AppStateProvider extends InheritedNotifier<AppStateController> {
  const AppStateProvider({
    super.key,
    required AppStateController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Obtains the [AppStateController] and registers [context] to rebuild when state changes.
  static AppStateController of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    assert(provider != null, 'No AppStateProvider found in context');
    return provider!.notifier!;
  }

  /// Obtains the [AppStateController] without registering [context] to rebuild.
  /// Ideal for action callbacks and event handlers.
  static AppStateController read(BuildContext context) {
    final provider = context.getInheritedWidgetOfExactType<AppStateProvider>();
    assert(provider != null, 'No AppStateProvider found in context');
    return provider!.notifier!;
  }
}
