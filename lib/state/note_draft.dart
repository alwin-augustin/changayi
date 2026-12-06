import 'package:flutter/foundation.dart';
import '../models/note.dart';

/// Preserves an in-progress note draft across tab switches on tablet rail
/// shells (where switching destinations is a single tap away) without keeping
/// off-screen tabs mounted.
class NoteDraftController extends ChangeNotifier {
  bool _composing = false;
  Note? _editingNote;
  String _text = '';

  bool get composing => _composing;
  Note? get editingNote => _editingNote;
  String get text => _text;

  void startNew() {
    _composing = true;
    _editingNote = null;
    _text = '';
    notifyListeners();
  }

  void startEditing(Note note) {
    _composing = true;
    _editingNote = note;
    _text = note.content;
    notifyListeners();
  }

  void updateText(String value) {
    _text = value;
  }

  void clear() {
    if (!_composing && _editingNote == null && _text.isEmpty) return;
    _composing = false;
    _editingNote = null;
    _text = '';
    notifyListeners();
  }
}
