import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/observation.dart';
import '../models/saved_stone.dart';
import '../models/note.dart';
import '../data/write_queue.dart';
import '../repositories/aliya_repository.dart';

class AppStateController extends ChangeNotifier {
  final AliyaRepository _repository;

  List<Observation> _observations = const [];
  List<SavedStoneWithObservation> _savedStones = [];
  List<Note> _notes = [];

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

  AppStateController({required AliyaRepository repository})
      : _repository = repository {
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
    return _savedStones.any((s) => s.stone.observationId == obs.id);
  }

  int _resolveObservationIndex() {
    final now = DateTime.now();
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

  Future<void> toggleSave() async {
    final obs = currentObservation;
    if (obs == null) return;

    final isSaved =
        _savedStones.any((s) => s.stone.observationId == obs.id);

    if (isSaved) {
      _savedStones
          .removeWhere((s) => s.stone.observationId == obs.id);
      _savedStonesView = UnmodifiableListView(_savedStones);
      notifyListeners();

      await _stoneWrites.chain(() async {
        try {
          await _repository.removeStone(obs.id);
        } catch (e, st) {
          if (kDebugMode) debugPrint('removeStone failed: $e\n$st');
        }
      });
    } else {
      final pair = SavedStoneWithObservation(
        stone: SavedStone(observationId: obs.id, savedAt: DateTime.now()),
        observation: obs,
      );
      _savedStones.insert(0, pair);
      _savedStonesView = UnmodifiableListView(_savedStones);
      notifyListeners();

      await _stoneWrites.chain(() async {
        try {
          await _repository.saveStone(obs.id);
        } catch (e, st) {
          if (kDebugMode) debugPrint('saveStone failed: $e\n$st');
        }
      });
    }
  }

  Future<void> removeSavedStone(String id) async {
    _savedStones.removeWhere((s) => s.stone.observationId == id);
    _savedStonesView = UnmodifiableListView(_savedStones);
    notifyListeners();

    await _stoneWrites.chain(() async {
      try {
        await _repository.removeStone(id);
      } catch (e, st) {
        if (kDebugMode) debugPrint('removeStone failed: $e\n$st');
      }
    });
  }

  Future<void> restoreSavedStone(SavedStoneWithObservation stone,
      {int at = 0}) async {
    if (_savedStones.any(
        (s) => s.stone.observationId == stone.stone.observationId)) {
      return;
    }
    final index = at.clamp(0, _savedStones.length);
    _savedStones.insert(index, stone);
    _savedStonesView = UnmodifiableListView(_savedStones);
    notifyListeners();

    await _stoneWrites.chain(() async {
      try {
        await _repository.restoreStone(stone.stone);
      } catch (e, st) {
        if (kDebugMode) debugPrint('restoreStone failed: $e\n$st');
      }
    });
  }

  Future<void> addNote(Note note) async {
    _notes.insert(0, note);
    _notesView = UnmodifiableListView(_notes);
    notifyListeners();

    await _noteWrites.chain(() async {
      try {
        await _repository.addNote(note);
      } catch (e, st) {
        if (kDebugMode) debugPrint('addNote failed: $e\n$st');
      }
    });
  }

  Future<void> removeNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    _notesView = UnmodifiableListView(_notes);
    notifyListeners();

    await _noteWrites.chain(() async {
      try {
        await _repository.removeNote(id);
      } catch (e, st) {
        if (kDebugMode) debugPrint('removeNote failed: $e\n$st');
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
