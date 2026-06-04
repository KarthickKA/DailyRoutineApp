import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';

class ApiService {

  static const String baseUrl = "http://10.0.2.2:8080";

  // ─── HELPERS ────────────────────────────────────────────────
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await _getToken();
    return {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    };
  }

  // ─── AUTH ────────────────────────────────────────────────────
  static Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/users/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "email": email, "password": password}),
      ).timeout(const Duration(seconds: 20));

      return response.statusCode == 200;
    } catch (e) {
      print("Register error: $e");
    }
    return false;
  }

  static Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final token = jsonDecode(response.body)["token"];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", token);
        return true;
      }
    } catch (e) {
      print("Login error: $e");
    }
    return false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }

  // ─── TASKS ───────────────────────────────────────────────────
  static Future<List<Task>> fetchTasks() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/tasks"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((t) => Task.fromJson(t)).toList();
      }
    } catch (e) { print("fetchTasks error: $e"); }
    return [];
  }

  static Future<Task?> createTask(String title, String description) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/tasks"),
        headers: await _authHeaders(),
        body: jsonEncode({"title": title, "description": description}),
      );
      if (response.statusCode == 200) {
        return Task.fromJson(jsonDecode(response.body));
      }
    } catch (e) { print("createTask error: $e"); }
    return null;
  }

  static Future<Task?> updateTask(int id, String title, String description) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/tasks/$id"),
        headers: await _authHeaders(),
        body: jsonEncode({"title": title, "description": description}),
      );
      if (response.statusCode == 200) {
        return Task.fromJson(jsonDecode(response.body));
      }
    } catch (e) { print("updateTask error: $e"); }
    return null;
  }

  static Future<bool> completeTask(int id) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/tasks/$id/complete"),
        headers: await _authHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) { print("completeTask error: $e"); return false; }
  }

  static Future<bool> deleteTask(int id) async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/api/tasks/$id"),
        headers: await _authHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) { print("deleteTask error: $e"); return false; }
  }

  // ─── DAILY CHALLENGE ─────────────────────────────────────────
  static Future<Map<String, dynamic>?> getDailyTask() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/challenges/today"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { print("getDailyTask error: $e"); }
    return null;
  }

  static Future<Map<String, dynamic>?> completeDailyTask(int id) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/challenges/$id/complete"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { print("completeDailyTask error: $e"); }
    return null;
  }

  // ─── STREAK ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getStreak() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/streak"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { print("getStreak error: $e"); }
    return null;
  }

  // ─── PROFILE ─────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getProfile() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/users/profile"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { print("getProfile error: $e"); }
    return null;
  }
}
