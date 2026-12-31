import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

const _key = 'notes';

Future<List<Note>> loadNotes() async {
  final prefs = await SharedPreferences.getInstance();
  final text = prefs.getString(_key);
  if (text == null) return [];
  return [
    for (final item in jsonDecode(text) as List)
      Note.fromJson(item as Map<String, dynamic>),
  ];
}

Future<bool> saveNotes(List<Note> notes) async {
  final prefs = await SharedPreferences.getInstance();
  final text = jsonEncode([for (final note in notes) note.toJson()]);
  return prefs.setString(_key, text);
}
