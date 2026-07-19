import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/observation.dart';
import '../models/saved_stone.dart';
import '../models/note.dart';
import '../data/write_queue.dart';
import '../repositories/app_repository.dart';

class AppStateController extends ChangeNotifier {
  final AppRepository _repository;
  final DateTime Function() _clock;

  List<Observation> _observations = const [];
  List<SavedStoneWithObservation> _savedStones = [];
  List<Note> _notes = [];
  Set<String> _savedObservationIds = <String>{};

  List<SavedStoneWithObservation> _savedStonesView = const [];
  List<Note> _notesView = const [];

  bool _isLoading = true;
  String? _errorMessage;

  // Cached index of today's observation. Invalidated when the day changes.
  int? _cachedObsIndex;
  String? _cachedObsDate;

  final WriteQueue _stoneWrites = WriteQueue();
  final WriteQueue _noteWrites = WriteQueue();

  bool _disposed = false;

  AppStateController({
    required AppRepository repository,
    DateTime Function()? clock,
  })  : _repository = repository,
        _clock = clock ?? DateTime.now {
    _init();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<SavedStoneWithObservation> get savedStones => _savedStonesView;
  List<Note> get notes => _notesView;

  Observation? get currentObservation {
    if (_observations.isEmpty) return null;
    return _observations[_resolveObservationIndex()];
  }

  bool get isCurrentSaved {
    final obs = currentObservation;
    if (obs == null) return false;
    return _savedObservationIds.contains(obs.id);
  }

  /// Invalidates today's cached observation after the app returns from the
  /// background. Android commonly keeps the process alive overnight, so this
  /// is what makes a tapped morning notification open the new day's text.
  bool refreshForCurrentDay() {
    final today = Observation.formatDate(_clock());
    if (_cachedObsDate == today) return false;

    _cachedObsIndex = null;
    _cachedObsDate = null;
    if (!_disposed) notifyListeners();
    return true;
  }

  int _resolveObservationIndex() {
    final now = _clock();
    final today = Observation.formatDate(now);
    if (_cachedObsIndex != null && _cachedObsDate == today) {
      return _cachedObsIndex!;
    }

    int index = _observations.indexWhere((obs) => obs.publishDate == today);
    if (index == -1) {
      // Deterministic rotation when today is outside the bundled range.
      final firstDate = DateTime.parse(_observations.first.publishDate);
      final daysSinceEpoch =
          DateTime(now.year, now.month, now.day).difference(firstDate).inDays;
      final len = _observations.length;
      index = ((daysSinceEpoch % len) + len) % len;
    }

    _cachedObsIndex = index;
    _cachedObsDate = today;
    return index;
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
    notifyListeners();
  }

  void _publishStones() {
    _savedStonesView = UnmodifiableListView(_savedStones);
    if (!_disposed) notifyListeners();
  }

  void _publishNotes() {
    _notesView = UnmodifiableListView(_notes);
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

  Future<void> removeNote(String id) async {
    final index = _notes.indexWhere((note) => note.id == id);
    final removed = index == -1 ? null : _notes.removeAt(index);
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

  static AppStateController of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    assert(provider != null, 'No AppStateProvider found in context');
    return provider!.notifier!;
  }
}
