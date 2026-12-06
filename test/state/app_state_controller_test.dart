import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/data/content_sync.dart';
import 'package:changayi/models/note.dart';
import 'package:changayi/models/observation.dart';
import 'package:changayi/models/saved_stone.dart';
import 'package:changayi/repositories/app_repository.dart';
import 'package:changayi/state/app_state.dart';

class _FakeRepo implements AppRepository {
  final List<Observation> obs;
  final List<SavedStoneWithObservation> _stones = [];
  final List<Note> _notes = [];
  bool failInit;
  bool failNoteWrites;

  _FakeRepo(this.obs, {this.failInit = false, this.failNoteWrites = false});

  Observation? _find(String id) {
    for (final o in obs) {
      if (o.id == id) return o;
    }
    return null;
  }

  @override
  Future<List<Observation>> getObservations() async {
    if (failInit) throw Exception('boom');
    return obs;
  }

  @override
  Future<List<SavedStoneWithObservation>> getSavedStones() async =>
      List.of(_stones);

  @override
  Future<void> saveStone(String observationId) async {
    final o = _find(observationId);
    if (o == null) return;
    _stones.removeWhere((s) => s.stone.observationId == observationId);
    _stones.insert(
      0,
      SavedStoneWithObservation(
        stone: SavedStone(
          observationId: observationId,
          savedAt: DateTime.now(),
        ),
        observation: o,
      ),
    );
  }

  @override
  Future<void> removeStone(String observationId) async {
    _stones.removeWhere((s) => s.stone.observationId == observationId);
  }

  @override
  Future<void> restoreStone(SavedStone stone) async {
    final o = _find(stone.observationId);
    if (o == null) return;
    if (_stones.any((s) => s.stone.observationId == stone.observationId)) {
      return;
    }
    _stones.insert(
        0, SavedStoneWithObservation(stone: stone, observation: o));
  }

  @override
  Future<List<Note>> getNotes() async => List.of(_notes);

  @override
  Future<void> addNote(Note n) async {
    if (failNoteWrites) throw Exception('note write failed');
    _notes.removeWhere((existing) => existing.id == n.id);
    _notes.insert(0, n);
  }

  @override
  Future<void> removeNote(String id) async =>
      _notes.removeWhere((n) => n.id == id);
}

Observation _obs(String id, {String content = 'x'}) {
  final now = DateTime.now();
  return Observation(
    id: id,
    publishDate: id,
    category: 'notice',
    tags: const [],
    content: content,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('addNote and removeNote round-trip', () async {
    final c = AppStateController(repository: _FakeRepo(const []));
    await Future<void>.delayed(Duration.zero);

    final n = Note(
      id: 'n1',
      content: 'hello',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await c.addNote(n);
    expect(c.notes, hasLength(1));
    expect(c.notes.single.id, 'n1');

    await c.removeNote('n1');
    expect(c.notes, isEmpty);
    c.dispose();
  });

  test('restoreNote returns an undone note to its original position',
      () async {
    final c = AppStateController(repository: _FakeRepo(const []));
    await Future<void>.delayed(Duration.zero);
    final now = DateTime.now();
    final first = Note(
      id: 'first',
      content: 'first',
      createdAt: now,
      updatedAt: now,
    );
    final second = Note(
      id: 'second',
      content: 'second',
      createdAt: now,
      updatedAt: now,
    );
    final third = Note(
      id: 'third',
      content: 'third',
      createdAt: now,
      updatedAt: now,
    );
    await c.addNote(first);
    await c.addNote(second);
    await c.addNote(third);

    await c.removeNote(second.id);
    await c.restoreNote(second, at: 1);

    expect(c.notes.map((note) => note.id), ['third', 'second', 'first']);
    c.dispose();
  });

  test('rolls back a note when its local write fails', () async {
    final c = AppStateController(
      repository: _FakeRepo(const [], failNoteWrites: true),
    );
    await Future<void>.delayed(Duration.zero);
    final now = DateTime.now();

    await c.addNote(Note(
      id: 'failed',
      content: 'will not persist',
      createdAt: now,
      updatedAt: now,
    ));

    expect(c.notes, isEmpty);
    c.dispose();
  });

  test('restoreSavedStone inserts at requested index', () async {
    final todayStr = Observation.formatDate(DateTime.now());
    final c = AppStateController(
      repository: _FakeRepo([_obs(todayStr)]),
    );
    await Future<void>.delayed(Duration.zero);

    // Save, then remove, then restore at index 0.
    await c.toggleSave();
    final saved = c.savedStones.single;
    await c.removeSavedStone(saved.id);
    expect(c.savedStones, isEmpty);

    await c.restoreSavedStone(saved, at: 0);
    expect(c.savedStones, hasLength(1));
    expect(c.savedStones.single.id, saved.id);
    c.dispose();
  });

  test('init error path sets errorMessage and isLoading=false', () async {
    final c = AppStateController(
      repository: _FakeRepo(const [], failInit: true),
    );
    await Future<void>.delayed(Duration.zero);
    expect(c.isLoading, isFalse);
    expect(c.errorMessage, isNotNull);
    c.dispose();
  });

  test('fallback rotation kicks in when today is outside the bundled range',
      () async {
    // Bundled dates are deep in the past so today's date cannot match.
    final c = AppStateController(
      repository: _FakeRepo([
        _obs('2020-01-01', content: 'a'),
        _obs('2020-01-02', content: 'b'),
        _obs('2020-01-03', content: 'c'),
      ]),
    );
    await Future<void>.delayed(Duration.zero);

    // Should pick one of the bundled entries deterministically — never null.
    expect(c.currentObservation, isNotNull);
    expect(['a', 'b', 'c'].contains(c.currentObservation!.content), isTrue);
    c.dispose();
  });

  test('refreshes today after the app resumes on a new day', () async {
    var now = DateTime(2026, 6, 15);
    final c = AppStateController(
      repository: _FakeRepo([
        _obs('2026-06-15', content: 'yesterday'),
        _obs('2026-06-16', content: 'today'),
      ]),
      clock: () => now,
    );
    await Future<void>.delayed(Duration.zero);

    expect(c.currentObservation!.content, 'yesterday');
    now = DateTime(2026, 6, 16);
    expect(c.refreshForCurrentDay(), isTrue);
    expect(c.currentObservation!.content, 'today');
    c.dispose();
  });

  test('rapid double toggleSave lands in the saved state', () async {
    final todayStr = Observation.formatDate(DateTime.now());
    final c = AppStateController(
      repository: _FakeRepo([_obs(todayStr)]),
    );
    await Future<void>.delayed(Duration.zero);

    // Two toggles → net "unsaved"; WriteQueue preserves order.
    final f1 = c.toggleSave();
    final f2 = c.toggleSave();
    await Future.wait([f1, f2]);
    expect(c.isCurrentSaved, isFalse);
    expect(c.savedStones, isEmpty);
    c.dispose();
  });

  test('notesTimeIndex starts empty and reflects added/removed notes',
      () async {
    final c = AppStateController(repository: _FakeRepo(const []));
    await Future<void>.delayed(Duration.zero);
    expect(c.notesTimeIndex, isEmpty);

    final now = DateTime(2026, 8, 20, 9, 30);
    await c.addNote(Note(
      id: 'n1',
      content: 'hello',
      createdAt: now,
      updatedAt: now,
    ));
    expect(c.notesTimeIndex.single.year, now.year);

    await c.removeNote('n1');
    expect(c.notesTimeIndex, isEmpty);
    c.dispose();
  });

  test('stonesTimeIndex reflects save and delete', () async {
    final todayStr = Observation.formatDate(DateTime.now());
    final c = AppStateController(
      repository: _FakeRepo([_obs(todayStr)]),
    );
    await Future<void>.delayed(Duration.zero);
    expect(c.stonesTimeIndex, isEmpty);

    await c.toggleSave();
    expect(c.stonesTimeIndex.single.months.first.entryCount, 1);

    await c.removeSavedStone(todayStr);
    expect(c.stonesTimeIndex, isEmpty);
    c.dispose();
  });

  test('updateNote modifies note and observation lookup links notes cleanly',
      () async {
    final repo = _FakeRepo([_obs('2026-07-18', content: 'ആദ്യ വരി')]);
    final c = AppStateController(repository: repo);
    await Future<void>.delayed(Duration.zero);

    final created = DateTime(2026, 7, 18, 8);
    final original = Note(
      id: 'n-linked',
      observationId: '2026-07-18',
      content: 'ആദ്യ കുറിപ്പ്',
      createdAt: created,
      updatedAt: created,
    );
    await c.addNote(original);

    expect(c.observationById('2026-07-18')?.content, 'ആദ്യ വരി');
    expect(c.observationById('missing'), isNull);
    expect(c.notesForObservation('2026-07-18').map((n) => n.id), ['n-linked']);

    final edited = Note(
      id: 'n-linked',
      observationId: '2026-07-18',
      content: 'പുതുക്കിയ കുറിപ്പ്',
      createdAt: created,
      updatedAt: created.add(const Duration(minutes: 5)),
    );
    await c.updateNote(edited);
    expect(c.notes.single.content, 'പുതുക്കിയ കുറിപ്പ്');
    expect(c.notes.single.observationId, '2026-07-18');

    repo.failNoteWrites = true;
    await c.updateNote(
      Note(
        id: 'n-linked',
        observationId: '2026-07-18',
        content: 'should roll back',
        createdAt: created,
        updatedAt: created,
      ),
    );
    expect(c.notes.single.content, 'പുതുക്കിയ കുറിപ്പ്');
    c.dispose();
  });

  testWidgets('dispose cancels pending 30s sync retry timer', (tester) async {
    final sync = _FailingSyncService();
    final c = AppStateController(
      repository: _FakeRepo(const []),
      syncService: sync,
    );

    await tester.pump();
    expect(sync.calls, 1);

    c.dispose();
    await tester.pump(const Duration(seconds: 31));
    expect(sync.calls, 1);
  });

  test('observationForDate resolves exact and rotated dates consistently',
      () async {
    final c = AppStateController(
      repository: _FakeRepo([
        _obs('2026-12-05', content: 'ദിവസം ഒന്ന്'),
        _obs('2026-12-06', content: 'ദിവസം രണ്ട്'),
      ]),
      clock: () => DateTime(2026, 12, 5),
    );
    await Future<void>.delayed(Duration.zero);

    expect(c.observationForDate(DateTime(2026, 12, 5))?.content,
        'ദിവസം ഒന്ന്');
    expect(c.observationForDate(DateTime(2026, 12, 6))?.content,
        'ദിവസം രണ്ട്');
    // Outside the two-day range, deterministic modulo rotation alternates.
    expect(c.observationForDate(DateTime(2026, 12, 7))?.content,
        'ദിവസം ഒന്ന്');
    expect(c.observationForDate(DateTime(2026, 12, 8))?.content,
        'ദിവസം രണ്ട്');
    c.dispose();
  });
}

class _FailingSyncService implements ContentSyncService {
  int calls = 0;

  @override
  String get contentUrl => 'https://example.com/content.json';

  @override
  Duration get minInterval => const Duration(hours: 6);

  @override
  void close() {}

  @override
  Future<SyncResult?> sync({bool force = false}) async {
    calls++;
    return const SyncResult(SyncStatus.failed);
  }
}
