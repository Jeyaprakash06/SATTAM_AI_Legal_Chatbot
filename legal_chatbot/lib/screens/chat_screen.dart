
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../widgets/document_preview_card.dart';

import '../core/constants.dart';
import '../models/chat_models.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/language_switcher.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/upload_progress_bar.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _textController  = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode       = FocusNode();
  final _speechToText    = SpeechToText();

  bool _isListening    = false;
  bool _speechAvailable = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatControllerProvider).initSession();
    });
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speechToText.initialize();
    setState(() {});
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    _textController.clear();
    await ref.read(chatControllerProvider).sendMessage(text);
    _scrollToBottom();
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.isEmpty) return;
    final file = File(result.files.single.path!);
    await ref.read(chatControllerProvider).uploadDocument(file);
    _scrollToBottom();
  }

  Future<void> _toggleListening() async {
    if (!_speechAvailable) return;
    if (_isListening) {
      await _speechToText.stop();
      setState(() => _isListening = false);
    } else {
      final language = ref.read(currentLanguageProvider);
      final localeId = {'ta': 'ta_IN', 'hi': 'hi_IN'}[language] ?? 'en_IN';
      setState(() => _isListening = true);
      await _speechToText.listen(
        onResult: (result) {
          _textController.text = result.recognizedWords;
          if (result.finalResult) {
            setState(() => _isListening = false);
            _sendMessage(result.recognizedWords);
          }
        },
        localeId: localeId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages       = ref.watch(chatMessagesProvider);
    final isSending      = ref.watch(isSendingMessageProvider);
    final isUploading    = ref.watch(isUploadingProvider);
    final uploadProgress = ref.watch(uploadProgressProvider);
    final document       = ref.watch(currentDocumentProvider);
    final recommendedQs  = ref.watch(recommendedQuestionsProvider);

    ref.listen(chatMessagesProvider, (_, __) => _scrollToBottom());

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Sattam AI',
          style: GoogleFonts.poppins(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (ref.watch(currentDocumentProvider) != null)
            IconButton(
              icon: const Icon(Icons.analytics_outlined),
              tooltip: 'View Document Analysis',
              onPressed: () {
                final doc = ref.read(currentDocumentProvider)!;
                Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => DocumentPreviewScreen(document: doc)));
              },
            ),
          const LanguageSwitcherButton(),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const ChatDrawer(),
      body: Column(
        children: [
          if (isUploading)
            UploadProgressBar(progress: uploadProgress).animate().fadeIn(),
          if (document != null)
            _DocumentContextBanner(document: document)
                .animate()
                .slideY(begin: -0.5),
          Expanded(
            child: _MessageList(
              messages: messages,
              scrollController: _scrollController,
              onQuestionTap: (q) => _sendMessage(q),
            ),
          ),
          if (recommendedQs.isNotEmpty)
            _RecommendedQuestions(
              questions: recommendedQs,
              onTap: (q) {
                ref.read(recommendedQuestionsProvider.notifier).state = [];
                _sendMessage(q);
              },
            ).animate().slideY(begin: 1.0),
          _InputArea(
            controller: _textController,
            focusNode: _focusNode,
            isSending: isSending,
            isListening: _isListening,
            speechAvailable: _speechAvailable,
            onSend: () => _sendMessage(_textController.text),
            onAttach: _pickDocument,
            onMic: _toggleListening,
          ),
        ],
      ),
    );
  }
}






class ChatSessionItem {
  final String sessionId;
  final String title;
  const ChatSessionItem({required this.sessionId, required this.title});

  factory ChatSessionItem.fromJson(Map<String, dynamic> json) {
    return ChatSessionItem(
      sessionId: json['session_id'] as String,
      title:     json['title'] as String? ?? 'Chat',
    );
  }
}





class ChatDrawer extends ConsumerWidget {
  const ChatDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync  = ref.watch(sessionsProvider);
    final currentSession = ref.watch(currentSessionProvider);

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          
          DrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primary),
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.balance, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Text('Sattam AI',
                        style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      ref.read(chatControllerProvider).startNewChat();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: Text('New Chat',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),

          
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text('Recent Chats',
                style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[500],
                    letterSpacing: 0.5)),
          ),

          
          Expanded(
            child: sessionsAsync.when(
              data: (sessions) {
                if (sessions.isEmpty) {
                  return Center(
                    child: Text('No chats yet',
                        style: GoogleFonts.poppins(
                            color: Colors.grey[400], fontSize: 13)),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final item = sessions[index];
                    final isSelected =
                        currentSession?.sessionId == item.sessionId;

                    return _SessionTile(
                      item: item,
                      isSelected: isSelected,
                      onTap: () async {
                        await ref
                            .read(chatControllerProvider)
                            .switchToSession(item.sessionId);
                        if (context.mounted) Navigator.pop(context);
                      },
                      onDelete: () =>
                          _confirmDelete(context, ref, item.sessionId),
                    );
                  },
                );
              },
              loading: () =>
              const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Text('History unavailable',
                    style: GoogleFonts.poppins(color: Colors.grey[500])),
              ),
            ),
          ),

          
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('Export',
                style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[500],
                    letterSpacing: 0.5)),
          ),
          _ExportTile(
              icon: Icons.picture_as_pdf,
              label: 'Export as PDF',
              format: 'pdf'),
          _ExportTile(
              icon: Icons.description,
              label: 'Export as Text',
              format: 'txt'),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String sessionId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Chat',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text('This chat will be permanently deleted.',
            style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Delete',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(chatControllerProvider).deleteSession(sessionId);
      if (context.mounted) Navigator.pop(context);
    }
  }
}





class _SessionTile extends StatelessWidget {
  final ChatSessionItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SessionTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primary.withOpacity(0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Icon(
          Icons.chat_bubble_outline_rounded,
          size: 18,
          color: isSelected ? AppTheme.primary : Colors.grey[400],
        ),
        
        title: Text(
          item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight:
            isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? AppTheme.primary : Colors.black87,
          ),
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete_outline,
              size: 17, color: Colors.grey[400]),
          tooltip: 'Delete chat',
          onPressed: onDelete,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        onTap: onTap,
      ),
    );
  }
}







class _ExportTile extends ConsumerWidget {
  final IconData icon;
  final String label;
  final String format; 

  const _ExportTile(
      {required this.icon, required this.label, required this.format});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppTheme.primary, size: 20),
      title: Text(label,
          style: GoogleFonts.poppins(fontSize: 13)),
      onTap: () async {
        Navigator.pop(context);
        final session = ref.read(currentSessionProvider);
        if (session == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No active chat to export')),
          );
          return;
        }

        try {
          
          final bytes = await ref
              .read(apiServiceProvider)
              .exportChat(session.sessionId, format: format);

          final directory = await getTemporaryDirectory();
          final filename =
              'Sattam_Chat_${DateTime.now().millisecondsSinceEpoch}.$format';
          final file = File('${directory.path}/$filename');
          await file.writeAsBytes(bytes);

          await Share.shareXFiles(
            [XFile(file.path)],
            text: 'Sattam AI Chat Export',
          );
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Export failed: $e')),
            );
          }
        }
      },
    );
  }
}





class _MessageList extends StatelessWidget {
  final List<ChatMessage> messages;
  final ScrollController scrollController;
  final void Function(String) onQuestionTap;

  const _MessageList(
      {required this.messages,
        required this.scrollController,
        required this.onQuestionTap});

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) return const _EmptyState();
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        if (msg.isLoading) {
          return const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: TypingIndicator());
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: ChatBubble(message: msg, onQuestionTap: onQuestionTap)
              .animate()
              .fadeIn()
              .slideY(begin: 0.1),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('âš–ï¸', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Sattam AI',
              style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary)),
          Text('Your intelligent legal assistant',
              textAlign: TextAlign.center,
              style:
              GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600])),
        ],
      ).animate().fadeIn(delay: 200.ms),
    );
  }
}





class _RecommendedQuestions extends StatelessWidget {
  final List<String> questions;
  final void Function(String) onTap;
  const _RecommendedQuestions(
      {required this.questions, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: questions
            .map((q) => ActionChip(
          label: Text(q,
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppTheme.primary)),
          backgroundColor: AppTheme.tagBlue,
          onPressed: () => onTap(q),
        ))
            .toList(),
      ),
    );
  }
}





class _DocumentContextBanner extends ConsumerWidget {
  final LegalDocument document;
  const _DocumentContextBanner({required this.document});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: AppTheme.primary.withOpacity(0.08),
      child: Row(
        children: [
          const Icon(Icons.description, size: 18, color: AppTheme.primary),
          const SizedBox(width: 8),
          Expanded(
              child: Text('ðŸ“„ ${document.filename}',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600))),
          IconButton(
            icon: const Icon(Icons.close, size: 16, color: Colors.redAccent),
            onPressed: () =>
            ref.read(currentDocumentProvider.notifier).state = null,
          )
        ],
      ),
    );
  }
}





class _InputArea extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSending;
  final bool isListening;
  final bool speechAvailable;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final VoidCallback onMic;

  const _InputArea(
      {required this.controller,
        required this.focusNode,
        required this.isSending,
        required this.isListening,
        required this.speechAvailable,
        required this.onSend,
        required this.onAttach,
        required this.onMic});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(color: Colors.white),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
                onPressed: onAttach,
                icon: const Icon(Icons.attach_file_rounded),
                color: AppTheme.primary),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  hintText:
                  isListening ? 'ðŸŽ™ï¸ Listening...' : 'Ask a legal question...',
                  filled: true,
                  fillColor: AppTheme.background,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none),
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            if (speechAvailable)
              IconButton(
                  onPressed: onMic,
                  icon: Icon(
                      isListening ? Icons.mic : Icons.mic_none_rounded,
                      color: isListening ? Colors.red : AppTheme.primary)),
            const SizedBox(width: 4),
            CircleAvatar(
              backgroundColor: AppTheme.primary,
              child: IconButton(
                  onPressed: onSend,
                  icon: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20)),
            ),
          ],
        ),
      ),
    );
  }
}