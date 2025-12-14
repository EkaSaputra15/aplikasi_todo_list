// lib/services/local_storage_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';

class LocalStorageService {
  static const String _key = 'todos';

  // Menyimpan List<Todo> ke SharedPreferences
  static Future<void> saveTodos(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();

    // Konversi List<Todo> ke JSON String
    List<Map<String, dynamic>> todosJson = todos
        .map((todo) => todo.toJson())
        .toList();

    String todosString = jsonEncode(todosJson); // Menggunakan dart:convert

    await prefs.setString(_key, todosString); // Menyimpan String
  }

  // Memuat List<Todo> dari SharedPreferences
  static Future<List<Todo>> loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    String? todosString = prefs.getString(_key);

    if (todosString == null) {
      return [];
    }

    // Decode JSON String
    List<dynamic> todosJson = jsonDecode(
      todosString,
    ); // Menggunakan dart:convert

    // Konversi kembali List<dynamic> ke List<Todo>
    List<Todo> loadedTodos = todosJson
        .map((json) => Todo.fromJson(json))
        .toList();

    return loadedTodos;
  }
}
