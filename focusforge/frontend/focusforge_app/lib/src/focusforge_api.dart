import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

class FocusForgeApi {
  FocusForgeApi({
    this.baseUrl = const String.fromEnvironment(
      'FOCUSFORGE_API_BASE_URL',
      defaultValue: 'http://localhost:8080/api/v1',
    ),
  });

  final String baseUrl;
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Future<AuthSession> login(String email, String password) async {
    final json = await _post('/auth/login', {
      'email': email,
      'password': password,
    }, authenticated: false);
    final session = AuthSession.fromJson(json);
    setToken(session.accessToken);
    return session;
  }

  Future<AuthSession> register(
    String email,
    String password,
    String displayName,
    String timezone,
  ) async {
    final json = await _post('/auth/register', {
      'email': email,
      'password': password,
      'displayName': displayName,
      'timezone': timezone,
    }, authenticated: false);
    final session = AuthSession.fromJson(json);
    setToken(session.accessToken);
    return session;
  }

  Future<UserProfile> me() async =>
      UserProfile.fromJson(await _get('/users/me'));

  Future<TodayDashboard> today() async =>
      TodayDashboard.fromJson(await _get('/today'));

  Future<TodayDashboard> completeOnboarding({
    required String persona,
    required List<String> goals,
    required String focusStyle,
    required String coachTone,
  }) async {
    return TodayDashboard.fromJson(
      await _post('/onboarding/complete', {
        'persona': persona,
        'goals': goals,
        'focusStyle': focusStyle,
        'coachTone': coachTone,
        'dailyPlanningTime': '08:00:00',
      }),
    );
  }

  Future<TodayDashboard> createGoal(String title) async {
    await _post('/goals', {
      'title': title,
      'category': 'focus',
      'targetDate': DateTime.now()
          .add(const Duration(days: 30))
          .toIso8601String()
          .substring(0, 10),
    });
    return today();
  }

  Future<TodayDashboard> createHabit(String title) async {
    await _post('/habits', {
      'title': title,
      'category': 'routine',
      'frequencyRule': '{"type":"daily"}',
    });
    return today();
  }

  Future<TodayDashboard> createTask(String title) async {
    await _post('/tasks', {
      'title': title,
      'dueDate': DateTime.now().toIso8601String().substring(0, 10),
      'estimatedMinutes': 25,
      'priority': 2,
    });
    return today();
  }

  Future<TodayDashboard> completeTask(String taskId) async {
    await _post('/tasks/$taskId/complete', {});
    return today();
  }

  Future<TodayDashboard> checkinHabit(String habitId) async {
    await _post('/habits/$habitId/checkins', {
      'checkinDate': DateTime.now().toIso8601String().substring(0, 10),
      'completed': true,
      'skipped': false,
    });
    return today();
  }

  Future<List<TaskItem>> generateDailyTasks(int availableMinutes) async {
    final json = await _postRaw('/ai/daily-tasks/generate', {
      'date': DateTime.now().toIso8601String().substring(0, 10),
      'availableMinutes': availableMinutes,
      'includeMoodContext': true,
    });
    return asList(json).map((item) => TaskItem.fromJson(asMap(item))).toList();
  }

  Future<String> coach(String message) async {
    final json = await _post('/ai/coach/messages', {'message': message});
    return json['message']?.toString() ??
        'Start with the smallest useful action.';
  }

  Future<List<Challenge>> challenges() async {
    final json = await _getRaw('/challenges');
    return asList(json).map((item) => Challenge.fromJson(asMap(item))).toList();
  }

  Future<void> joinChallenge(String challengeId) =>
      _post('/challenges/$challengeId/join', {}).then((_) {});

  Future<Map<String, dynamic>> _get(String path) async =>
      asMap(await _getRaw(path));

  static const Duration _timeout = Duration(seconds: 15);

  Future<dynamic> _getRaw(String path) async {
    final response = await http
        .get(Uri.parse('$baseUrl$path'), headers: _headers())
        .timeout(_timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = true,
  }) async {
    return asMap(await _postRaw(path, body, authenticated: authenticated));
  }

  Future<dynamic> _postRaw(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = true,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$path'),
          headers: _headers(authenticated: authenticated),
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    return _decode(response);
  }

  Map<String, String> _headers({bool authenticated = true}) {
    return {
      'Content-Type': 'application/json',
      if (authenticated && _token != null) 'Authorization': 'Bearer $_token',
    };
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = response.body.isEmpty
          ? response.reasonPhrase
          : response.body;
      throw FocusForgeApiException(
        'Request failed (${response.statusCode}): $body',
      );
    }
    if (response.body.isEmpty) return <String, dynamic>{};
    return jsonDecode(response.body);
  }
}

class FocusForgeApiException implements Exception {
  const FocusForgeApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
