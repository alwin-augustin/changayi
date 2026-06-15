import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/observation.dart';
import '../models/saved_stone.dart';
import '../models/note.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class AliyaRepository {
  Future<List<Observation>> getObservations();
  Future<List<SavedStone>> getSavedStones();
  Future<void> saveSavedStones(List<SavedStone> stones);
  Future<List<Note>> getNotes();
  Future<void> saveNotes(List<Note> notes);
  Future<Map<int, bool>> getLikedMap();
  Future<void> saveLikedMap(Map<int, bool> likedMap);
}

class StaticAliyaRepository implements AliyaRepository {
  @override
  Future<List<Observation>> getObservations() async {
    final String jsonString = await rootBundle.loadString('assets/content.json');
    final List<dynamic> jsonList = jsonDecode(jsonString);
    
    return jsonList.map((json) => Observation.fromJson(json)).toList();
  }

  @override
  Future<List<SavedStone>> getSavedStones() async {
    final prefs = await SharedPreferences.getInstance();
    final String? stonesJson = prefs.getString('saved_stones');
    if (stonesJson == null) return [];
    
    final List<dynamic> jsonList = jsonDecode(stonesJson);
    return jsonList.map((json) => SavedStone.fromJson(json)).toList();
  }

  @override
  Future<void> saveSavedStones(List<SavedStone> stones) async {
    final prefs = await SharedPreferences.getInstance();
    final String stonesJson = jsonEncode(stones.map((s) => s.toJson()).toList());
    await prefs.setString('saved_stones', stonesJson);
  }

  @override
  Future<List<Note>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesJson = prefs.getString('notes');
    if (notesJson == null) return [];
    
    final List<dynamic> jsonList = jsonDecode(notesJson);
    return jsonList.map((json) => Note.fromJson(json)).toList();
  }

  @override
  Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final String notesJson = jsonEncode(notes.map((n) => n.toJson()).toList());
    await prefs.setString('notes', notesJson);
  }

  @override
  Future<Map<int, bool>> getLikedMap() async {
    final prefs = await SharedPreferences.getInstance();
    final String? likedJson = prefs.getString('liked_map');
    if (likedJson == null) return {};
    
    final Map<String, dynamic> jsonMap = jsonDecode(likedJson);
    return jsonMap.map((key, value) => MapEntry(int.parse(key), value as bool));
  }

  @override
  Future<void> saveLikedMap(Map<int, bool> likedMap) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> stringMap = likedMap.map((key, value) => MapEntry(key.toString(), value));
    await prefs.setString('liked_map', jsonEncode(stringMap));
  }
}
