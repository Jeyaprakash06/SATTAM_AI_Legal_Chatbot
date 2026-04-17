

import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/chat_models.dart';
import '../services/api_service.dart';
import '../core/constants.dart';
import '../screens/chat_screen.dart' show ChatSessionItem;



final apiServiceProvider           = Provider<ApiService>((ref) => ApiService());
final currentLanguageProvider      = StateProvider<String>((ref) => 'en');
final currentSessionProvider       = StateProvider<ChatSession?>((ref) => null);
final currentDocumentProvider      = StateProvider<LegalDocument?>((ref) => null);
final isUploadingProvider          = StateProvider<bool>((ref) => false);
final uploadProgressProvider       = StateProvider<double>((ref) => 0.0);
final isSendingMessageProvider     = StateProvider<bool>((ref) => false);
final recommendedQuestionsProvider = StateProvider<List<String>>((ref) => []);


final sessionsProvider = FutureProvider<List<ChatSessionItem>>((ref) async {
  final api   = ref.watch(apiServiceProvider);
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getString(StorageKeys.userId) ?? 'user_default';
  return api.getAllSessions(userId);
});



class ChatMessagesNotifier extends StateNotifier<List<ChatMessage>> {
  ChatMessagesNotifier() : super([]);
  final _uuid = const Uuid();

  void addMessage(ChatMessage msg)         => state = [...state, msg];
  void setMessages(List<ChatMessage> msgs) => state = msgs;
  void clear()                             => state = [];

  void addLoadingMessage() => state = [
    ...state,
    ChatMessage(
      id: 'loading_${_uuid.v4()}',
      role: MessageRole.assistant,
      content: '',
      timestamp: DateTime.now(),
      isLoading: true,
    ),
  ];

  void replaceLoadingWithMessage(ChatMessage msg) =>
      state = [...state.where((m) => !m.isLoading), msg];

  void removeLoadingMessages() =>
      state = state.where((m) => !m.isLoading).toList();
}

final chatMessagesProvider =
StateNotifierProvider<ChatMessagesNotifier, List<ChatMessage>>(
        (ref) => ChatMessagesNotifier());



class ChatController {
  final Ref ref;
  final _uuid = const Uuid();

  ChatController(this.ref);

  ApiService get _api => ref.read(apiServiceProvider);

  Future<void> initSession({String? documentId}) async {
    final prefs  = await SharedPreferences.getInstance();
    final userId = prefs.getString(StorageKeys.userId)    ?? 'user_${_uuid.v4().substring(0, 8)}';
    final lang   = prefs.getString(StorageKeys.language)  ?? 'en';
    final sessId = prefs.getString(StorageKeys.sessionId) ?? 'session_${_uuid.v4()}';

    if (!prefs.containsKey(StorageKeys.userId)) {
      await prefs.setString(StorageKeys.userId, userId);
    }
    await prefs.setString(StorageKeys.sessionId, sessId);

    ref.read(currentSessionProvider.notifier).state = ChatSession(
      sessionId: sessId,
      userId: userId,
      language: lang,
      documentId: documentId,
      createdAt: DateTime.now(),
      greeting: 'Hello! I am your Sattam Legal Assistant.',
    );
    ref.read(currentLanguageProvider.notifier).state = lang;

    ref.read(chatMessagesProvider.notifier).addMessage(ChatMessage(
      id: _uuid.v4(),
      role: MessageRole.assistant,
      content: 'Hello! I am your Sattam Legal Assistant. How can I help you today?',
      timestamp: DateTime.now(),
      recommendedQuestions: const [
        'What is bail?',
        'What is an FIR?',
        'Explain Article 21',
        'What are my rights on arrest?',
      ],
    ));
  }

  Future<void> switchLanguage(String code) async {
    ref.read(currentLanguageProvider.notifier).state = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.language, code);
    final verify = prefs.getString(StorageKeys.language);
    print('>>> switchLanguage saved: $verify');

    final msg = {
      'ta': 'à®®à¯Šà®´à®¿ à®¤à®®à®¿à®´à¯à®•à¯à®•à¯ à®®à®¾à®±à¯à®±à®ªà¯à®ªà®Ÿà¯à®Ÿà®¤à¯.',
      'hi': 'à¤­à¤¾à¤·à¤¾ à¤¹à¤¿à¤‚à¤¦à¥€ à¤®à¥‡à¤‚ à¤¬à¤¦à¤² à¤¦à¥€ à¤—à¤ˆ à¤¹à¥ˆà¥¤',
      'te': 'à°­à°¾à°· à°¤à±†à°²à±à°—à±à°•à°¿ à°®à°¾à°°à±à°šà°¬à°¡à°¿à°‚à°¦à°¿.',
      'ml': 'à´­à´¾à´· à´®à´²à´¯à´¾à´³à´¤àµà´¤à´¿à´²àµ‡à´•àµà´•àµ à´®à´¾à´±àµà´±à´¿.',
      'kn': 'à²­à²¾à²·à³† à²•à²¨à³à²¨à²¡à²•à³à²•à³† à²¬à²¦à²²à²¾à²¯à²¿à²¸à²²à²¾à²—à²¿à²¦à³†.',
    }[code] ?? 'Language switched to English.';

    ref.read(chatMessagesProvider.notifier).addMessage(ChatMessage(
      id: _uuid.v4(),
      role: MessageRole.assistant,
      content: msg,
      timestamp: DateTime.now(),
    ));
  }

  Future<void> uploadDocument(File file) async {
    final session = ref.read(currentSessionProvider);
    if (session == null) return;

    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(StorageKeys.language) ?? 'en';

    ref.read(isUploadingProvider.notifier).state    = true;
    ref.read(uploadProgressProvider.notifier).state = 0.1;

    try {
      final doc = await _api.uploadDocument(
        file:      file,
        sessionId: session.sessionId,
        userId:    session.userId,
        language: (await SharedPreferences.getInstance()).getString(StorageKeys.language) ?? 'en',
      );
      ref.read(currentDocumentProvider.notifier).state = doc;
      ref.read(chatMessagesProvider.notifier).addMessage(ChatMessage(
        id:        _uuid.v4(),
        role:      MessageRole.assistant,
        content:   'ðŸ“„ **${doc.filename}**\n\n${doc.summary}',
        timestamp: DateTime.now(),
      ));
      if (doc.recommendedQuestions.isNotEmpty) {
        ref.read(recommendedQuestionsProvider.notifier).state =
            doc.recommendedQuestions;
      }
    } catch (e) {
      _addErrorMessage('Upload failed: $e');
    } finally {
      ref.read(isUploadingProvider.notifier).state    = false;
      ref.read(uploadProgressProvider.notifier).state = 0.0;
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    final session = ref.read(currentSessionProvider);
    if (session == null) return;

    ref.read(chatMessagesProvider.notifier).addMessage(ChatMessage(
      id: _uuid.v4(), role: MessageRole.user,
      content: text.trim(), timestamp: DateTime.now(),
    ));
    ref.read(recommendedQuestionsProvider.notifier).state = [];
    ref.read(isSendingMessageProvider.notifier).state     = true;
    ref.read(chatMessagesProvider.notifier).addLoadingMessage();

    try {
      final response = await _api.sendMessage(
        sessionId:  session.sessionId,
        userId:     session.userId,
        message:    text.trim(),
        language: (await SharedPreferences.getInstance()).getString(StorageKeys.language) ?? 'en',
        documentId: ref.read(currentDocumentProvider)?.documentId,
      );
      ref.read(chatMessagesProvider.notifier).replaceLoadingWithMessage(
        ChatMessage(
          id: _uuid.v4(), role: MessageRole.assistant,
          content: response['answer'] as String? ?? 'Could not process that.',
          timestamp: DateTime.now(),
        ),
      );
    } catch (e) {
      ref.read(chatMessagesProvider.notifier).removeLoadingMessages();
      _addErrorMessage('Sorry, I am having trouble connecting. Please try again.');
    } finally {
      ref.read(isSendingMessageProvider.notifier).state = false;
    }
  }

  
  Future<void> deleteSession(String sessionId) async {
    try {
      await _api.deleteSession(sessionId);

      
      final current = ref.read(currentSessionProvider);
      if (current?.sessionId == sessionId) {
        await startNewChat();
      } else {
        ref.invalidate(sessionsProvider);
      }
    } catch (e) {
      _addErrorMessage('Could not delete session.');
    }
  }

  void _addErrorMessage(String text) {
    ref.read(chatMessagesProvider.notifier).addMessage(ChatMessage(
      id: const Uuid().v4(),
      role: MessageRole.assistant,
      content: 'âš ï¸ $text',
      timestamp: DateTime.now(),
    ));
  }
}

extension ChatControllerExtension on ChatController {
  Future<void> switchToSession(String sessionId) async {
    try {
      ref.read(chatMessagesProvider.notifier).clear();
      final history = await _api.getChatHistory(sessionId);
      ref.read(chatMessagesProvider.notifier).setMessages(history);
      final prefs  = await SharedPreferences.getInstance();
      final userId = prefs.getString(StorageKeys.userId) ?? 'user_default';
      await prefs.setString(StorageKeys.sessionId, sessionId);
      ref.read(currentSessionProvider.notifier).state = ChatSession(
        sessionId: sessionId, userId: userId,
        language: ref.read(currentLanguageProvider),
        createdAt: DateTime.now(), greeting: 'Welcome back!',
      );
      ref.read(currentDocumentProvider.notifier).state       = null;
      ref.read(recommendedQuestionsProvider.notifier).state  = [];
    } catch (e) {
      _addErrorMessage('Could not load chat history.');
    }
  }

  Future<void> startNewChat() async {
    final prefs       = await SharedPreferences.getInstance();
    final newSessionId = 'session_${const Uuid().v4()}';
    await prefs.setString(StorageKeys.sessionId, newSessionId);
    ref.read(chatMessagesProvider.notifier).clear();
    ref.read(currentDocumentProvider.notifier).state      = null;
    ref.read(recommendedQuestionsProvider.notifier).state = [];
    await initSession();
    ref.invalidate(sessionsProvider);
  }
}

final chatControllerProvider =
Provider<ChatController>((ref) => ChatController(ref));