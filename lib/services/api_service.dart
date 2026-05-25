// ============================================================
// FILE: lib/services/api_service.dart
// ============================================================

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    return kIsWeb ? 'http://localhost:3000/api' : 'http://10.0.2.2:3000/api';
  }

  static String? _token;

  static void setToken(String? token) {
    _token = token;
  }

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // ─── AUTH ──────────────────────────────────────────────────

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    return _parseResponse(response);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _parseResponse(response);
  }

  static Future<Map<String, dynamic>> getProfile(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/profile'),
      headers: _headers,
    );
    return _parseResponse(response);
  }

  // ─── SUBJECTS ──────────────────────────────────────────────

  static Future<Map<String, dynamic>> getSubjects() async {
    final response = await http.get(
      Uri.parse('$baseUrl/subjects'),
      headers: _headers,
    );
    return _parseResponse(response);
  }

  // ─── EXAMS ─────────────────────────────────────────────────

  static Future<Map<String, dynamic>> getExams({int? subjectId}) async {
    String url = '$baseUrl/exams';
    if (subjectId != null) url += '?subject_id=$subjectId';
    final response = await http.get(Uri.parse(url), headers: _headers);
    return _parseResponse(response);
  }

  // ─── QUESTIONS ─────────────────────────────────────────────

  static Future<Map<String, dynamic>> getQuestions(int examId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/questions?exam_id=$examId'),
      headers: _headers,
    );
    return _parseResponse(response);
  }

  // ─── RESULTS ───────────────────────────────────────────────

  static Future<Map<String, dynamic>> submitExam({
    required int userId,
    required int examId,
    required int durationSeconds,
    required List<Map<String, dynamic>> answers,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/results/submit'),
      headers: _headers,
      body: jsonEncode({
        'exam_id': examId,
        'duration_seconds': durationSeconds,
        'answers': answers,
      }),
    );
    return _parseResponse(response);
  }

  static Future<Map<String, dynamic>> getHistory(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/results/history'),
      headers: _headers,
    );
    return _parseResponse(response);
  }

  static Future<Map<String, dynamic>> getAnalysis(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/results/analysis'),
      headers: _headers,
    );
    return _parseResponse(response);
  }

  // ─── HELPER ────────────────────────────────────────────────

  static Map<String, dynamic> _parseResponse(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map<String, dynamic>) {
        if (data.containsKey('success')) return data;
        if (response.statusCode >= 400) {
          final message = data['message'];
          return {
            'success': false,
            'message': message is List ? message.join(', ') : (message ?? 'Máy chủ trả về lỗi'),
          };
        }
        return data;
      }
      return {
        'success': false,
        'message': 'Dữ liệu server không đúng định dạng',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi phân tích dữ liệu từ server',
      };
    }
  }
}
