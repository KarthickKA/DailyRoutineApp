import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint, ValueNotifier;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/leaderboard_model.dart';
import '../models/task_model.dart';

class ApiService {

  static const String baseUrl = "http://127.0.0.1:8080";

  static final ValueNotifier<bool> sessionExpired = ValueNotifier(false);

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
      debugPrint("Attempting register to $baseUrl/api/users/register");
      final response = await http.post(
        Uri.parse("$baseUrl/api/users/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "email": email, "password": password}),
      ).timeout(const Duration(seconds: 20));

      debugPrint("Register response: ${response.statusCode} - ${response.body}");
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Register error: $e");
    }
    return false;
  }

  static Future<bool> login(String email, String password) async {
    try {
      debugPrint("Attempting login to $baseUrl/api/auth/login");
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      ).timeout(const Duration(seconds: 20));

      debugPrint("Login response: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200) {
        final token = jsonDecode(response.body)["token"];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", token);
        return true;
      }
    } catch (e) {
      debugPrint("Login error: $e");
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
    } catch (e) { debugPrint("fetchTasks error: $e"); }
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
    } catch (e) { debugPrint("createTask error: $e"); }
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
    } catch (e) { debugPrint("updateTask error: $e"); }
    return null;
  }

  static Future<bool> completeTask(int id) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/tasks/$id/complete"),
        headers: await _authHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) { debugPrint("completeTask error: $e"); return false; }
  }

  static Future<bool> deleteTask(int id) async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/api/tasks/$id"),
        headers: await _authHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) { debugPrint("deleteTask error: $e"); return false; }
  }

  // ─── DAILY CHALLENGE ─────────────────────────────────────────
  static Future<Map<String, dynamic>?> getDailyTask() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/challenges/today"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { debugPrint("getDailyTask error: $e"); }
    return null;
  }

  static Future<Map<String, dynamic>?> completeDailyTask(int id) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/challenges/$id/complete"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { debugPrint("completeDailyTask error: $e"); }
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
    } catch (e) { debugPrint("getStreak error: $e"); }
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
    } catch (e) { debugPrint("getProfile error: $e"); }
    return null;
  }

  // ─── ANALYTICS ────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getWeeklyAnalytics() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/analytics/weekly"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { debugPrint("getWeeklyAnalytics error: $e"); }
    return null;
  }

  // ─── XP ───────────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> addXp(int amount) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/xp/add"),
        headers: await _authHeaders(),
        body: jsonEncode({"amount": amount}),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { debugPrint("addXp error: $e"); }
    return null;
  }

  // ─── HABITS ───────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getHabits() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/habits"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { debugPrint("getHabits error: $e"); }
    return null;
  }

  static Future<Map<String, dynamic>?> createHabit(String name, String description) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/habits"),
        headers: await _authHeaders(),
        body: jsonEncode({"name": name, "description": description}),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { debugPrint("createHabit error: $e"); }
    return null;
  }

  static Future<Map<String, dynamic>?> checkInHabit(int habitId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/habits/$habitId/check-in"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { debugPrint("checkInHabit error: $e"); }
    return null;
  }

  static Future<Map<String, dynamic>?> deleteHabit(int habitId) async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/api/habits/$habitId"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { debugPrint("deleteHabit error: $e"); }
    return null;
  }

  // ─── STREAK FREEZE ────────────────────────────────────────────
  static Future<Map<String, dynamic>?> buyStreakFreeze() async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/streak/freeze"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) { debugPrint("buyStreakFreeze error: $e"); }
    return null;
  }

  // ─── LEADERBOARD ──────────────────────────────────────────────
  static Future<LeaderboardData?> getLeaderboard() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/leaderboard"),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json is Map<String, dynamic>) return LeaderboardData.fromJson(json);
      }
    } catch (e) { debugPrint("getLeaderboard error: $e"); }
    return null;
  }
}
