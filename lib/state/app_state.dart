import 'package:flutter/material.dart';
import '../models/observation.dart';
import '../models/saved_stone.dart';
import '../models/note.dart';
import '../repositories/aliya_repository.dart';

class AppStateController extends ChangeNotifier {
  final AliyaRepository _repository;

  List<Observation> _observations = [];
  List<SavedStone> _savedStones = [];
  List<Note> _notes = [];
  final Map<int, bool> _liked = {};

  bool _isLoading = true;
  String? _errorMessage;

  int get _currentObservationIndex {
    if (_observations.isEmpty) return 0;
    
    final today = DateTime.now();
    final todayStr = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    
    final index = _observations.indexWhere((obs) => obs.date == todayStr);
    if (index != -1) return index;
    
    // Fallback if today's date is not found in JSON (loops back)
    final epoch = DateTime(2026, 1, 1);
    final daysSinceEpoch = today.difference(epoch).inDays;
    return daysSinceEpoch % _observations.length;
  }

  AppStateController({required AliyaRepository repository}) : _repository = repository {
    _init();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<SavedStone> get savedStones => List.unmodifiable(_savedStones);
  List<Note> get notes => List.unmodifiable(_notes);
  
  Observation? get currentObservation {
    if (_observations.isEmpty) return null;
    return _observations[_currentObservationIndex];
  }

  bool get isCurrentSaved {
    if (currentObservation == null) return false;
    final curId = currentObservation!.date;
    return _savedStones.any((s) => s.id == curId);
  }

  bool get isCurrentLiked {
    return _liked[_currentObservationIndex] ?? false;
  }

  Future<void> _init() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _observations = await _repository.getObservations();
      _savedStones = await _repository.getSavedStones();
      _notes = await _repository.getNotes();
      
      final savedLiked = await _repository.getLikedMap();
      _liked.addAll(savedLiked);
    } catch (e) {
      _errorMessage = "പ്രശ്നം സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.";
    }

    _isLoading = false;
    notifyListeners();
  }

  void toggleSave() {
    if (currentObservation == null) return;
    
    final curId = currentObservation!.date;
    final isSaved = _savedStones.any((s) => s.id == curId);
    
    if (isSaved) {
      _savedStones.removeWhere((s) => s.id == curId);
    } else {
      _savedStones.insert(0, SavedStone(
        id: curId,
        text: currentObservation!.content,
        date: "ഇന്ന്",
      ));
    }
    
    _repository.saveSavedStones(_savedStones);
    notifyListeners();
  }

  void toggleLike() {
    _liked[_currentObservationIndex] = !isCurrentLiked;
    _repository.saveLikedMap(_liked);
    notifyListeners();
  }

  void removeSavedStone(String id) {
    _savedStones.removeWhere((s) => s.id == id);
    _repository.saveSavedStones(_savedStones);
    notifyListeners();
  }

  void addNote(Note note) {
    _notes.insert(0, note);
    _repository.saveNotes(_notes);
    notifyListeners();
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
