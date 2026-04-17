

import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:typed_data';
import '../core/constants.dart';
import '../models/chat_models.dart';
import '../screens/chat_screen.dart' show ChatSessionItem;

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 120),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: StorageKeys.authToken);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        print('âŒ API Error: ${error.requestOptions.path} â†’ ${error.message}');
        handler.next(error);
      },
    ));
  }

  Future<Map<String, dynamic>> sendMessage({
    required String sessionId,
    required String userId,
    required String message,
    required String language,
    String? documentId,
  }) async {
    final response = await _dio.post('/chat/ask', data: {
      'session_id': sessionId,
      'user_id':    userId,
      'question':   message,
      'language':   language,
      if (documentId != null) 'document_id': documentId,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<TermExplanation> explainTerm({
    required String term,
    required String language,
    String? context,
  }) async {
    final response = await _dio.get('/chat/explain', queryParameters: {
      'term':     term,
      'language': language,
      if (context != null && context.isNotEmpty) 'context': context,
    });
    final data = response.data;
    if (data is Map<String, dynamic>) return TermExplanation.fromJson(data);
    if (data is String) {
      return TermExplanation.fromJson(
          jsonDecode(data) as Map<String, dynamic>);
    }
    throw Exception('Unexpected explain response: ${data.runtimeType}');
  }

  Future<LegalDocument> uploadDocument({
    required String sessionId,
    required String userId,
    required String language,
    required File file,
    void Function(int, int)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'user_id':    userId,
      'session_id': sessionId,
      'language':   language,
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
    });
    final response = await _dio.post(
      '/documents/upload',
      data: formData,
      onSendProgress: onProgress,
      options: Options(headers: {'Content-Type': 'multipart/form-data'}),
    );
    return LegalDocument.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<ChatMessage>> getChatHistory(String sessionId) async {
    final response = await _dio.get('/chat/history/$sessionId');
    final history  = (response.data['history'] as List<dynamic>?) ?? [];
    final List<ChatMessage> messages = [];
    for (int i = 0; i < history.length; i++) {
      final item = history[i] as Map<String, dynamic>;
      if (item['user'] != null) {
        messages.add(ChatMessage(
          id: 'user_${sessionId}_$i',
          role: MessageRole.user,
          content: item['user'] as String,
          timestamp: DateTime.now(),
        ));
      }
      if (item['ai'] != null) {
        messages.add(ChatMessage(
          id: 'ai_${sessionId}_$i',
          role: MessageRole.assistant,
          content: item['ai'] as String,
          timestamp: DateTime.now(),
        ));
      }
    }
    return messages;
  }

  
  Future<List<ChatSessionItem>> getAllSessions(String userId) async {
    try {
      final response = await _dio.get('/chat/sessions/$userId');
      final data = (response.data['sessions'] as List<dynamic>?) ?? [];
      return data
          .map((e) => ChatSessionItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<Uint8List> exportChat(String sessionId, {String format = 'txt'}) async {
    final response = await _dio.get(
      '/chat/export/$sessionId',
      queryParameters: {'format': format},
      options: Options(responseType: ResponseType.bytes),
    );
    if (response.statusCode == 200) {
      return Uint8List.fromList(response.data as List<int>);
    }
    throw Exception('Export failed: ${response.statusCode}');
  }

  
  Future<void> deleteSession(String sessionId) async {
    await _dio.delete('/chat/session/$sessionId');
  }
}