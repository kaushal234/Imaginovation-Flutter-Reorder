import 'dart:convert';

import 'package:http/http.dart' as http;

const String baseUrl = 'http://10.0.2.2:8000/api';

class Task {
  Task({required this.id, required this.title, this.position, this.sortIndex});

  final int id;
  final String title;
  final int? position;
  final int? sortIndex;

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: (json['id'] as num).toInt(),
      title: json['title']?.toString() ?? '',
      position: (json['position'] as num?)?.toInt(),
      sortIndex: (json['sort_index'] as num?)?.toInt(),
    );
  }
}

class Api {
  Api._();
  static final Api instance = Api._();

  String? _token;
  bool get isLoggedIn => _token != null;

  // strategy -> list endpoint
  static const Map<String, String> _listPath = {
    'position': 'by-position',
    'shift': 'by-sort-index',
  };

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<void> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) throw _message(res);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    _token = body['token'].toString();
  }

  Future<void> logout() async {
    try {
      await http.post(Uri.parse('$baseUrl/logout'), headers: _headers);
    } catch (_) {
      // clear the token regardless
    }
    _token = null;
  }

  // Loads the list already ordered by the strategy's column:
  //   'position' -> GET /tasks/by-position
  //   'shift'    -> GET /tasks/by-sort-index
  Future<List<Task>> fetchTasks(String strategy) async {
    final path = _listPath[strategy] ?? 'by-position';
    final res = await http.get(Uri.parse('$baseUrl/tasks/$path'), headers: _headers);
    if (res.statusCode != 200) throw _message(res);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (body['data'] as List).cast<Map<String, dynamic>>();
    return list.map(Task.fromJson).toList();
  }

  Future<Task> reorderByPosition({
    required int id,
    int? beforeId,
    int? afterId,
  }) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/tasks/$id/reorder-position'),
      headers: _headers,
      body: jsonEncode({'before_id': beforeId, 'after_id': afterId}),
    );
    if (res.statusCode != 200) throw _message(res);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return Task.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Task> reorderByShift({required int id, required int to}) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/tasks/$id/reorder-shift'),
      headers: _headers,
      body: jsonEncode({'to': to}),
    );
    if (res.statusCode != 200) throw _message(res);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return Task.fromJson(body['data'] as Map<String, dynamic>);
  }

  String _message(http.Response res) {
    try {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return body['message']?.toString() ?? 'Request failed (${res.statusCode})';
    } catch (_) {
      return 'Request failed (${res.statusCode})';
    }
  }
}
