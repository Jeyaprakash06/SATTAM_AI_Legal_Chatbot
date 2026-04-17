



import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../core/constants.dart';
import '../models/chat_models.dart';
import '../providers/chat_provider.dart';
import 'term_explanation_sheet.dart';

class ChatBubble extends ConsumerWidget {
  final ChatMessage message;
  final void Function(String)? onQuestionTap;

  const ChatBubble({
    super.key,
    required this.message,
    this.onQuestionTap,
  });

  bool get _isUser => message.role == MessageRole.user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Align(
      alignment: _isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        child: Column(
          crossAxisAlignment:
          _isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _isUser ? AppTheme.userBubble : AppTheme.aiBubble,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(_isUser ? 18 : 4),
                  bottomRight: Radius.circular(_isUser ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _isUser
                  ? _UserContent(message: message)
                  : _AIContent(message: message, ref: ref),
            ),

            
            Padding(
              padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
              child: Text(
                DateFormat('HH:mm').format(message.timestamp),
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.grey[500],
                ),
              ),
            ),

            
            if (!_isUser && message.sourceClauses.isNotEmpty)
              _SourcesChip(clauses: message.sourceClauses),
          ],
        ),
      ),
    );
  }
}





class _UserContent extends StatelessWidget {
  final ChatMessage message;
  const _UserContent({required this.message});

  @override
  Widget build(BuildContext context) {
    return Text(
      message.content,
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: AppTheme.userBubbleText,
        height: 1.5,
      ),
    );
  }
}





class _AIContent extends ConsumerWidget {
  final ChatMessage message;
  final WidgetRef ref;

  const _AIContent({required this.message, required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _buildTappableText(context, message.content, ref);
  }

  Widget _buildTappableText(BuildContext context, String text, WidgetRef ref) {
    
    final language = ref.read(currentLanguageProvider);
    final spans = <InlineSpan>[];
    final parts = text.split('\n');

    for (int i = 0; i < parts.length; i++) {
      final line = parts[i];

      if (line.startsWith('# ') || line.startsWith('## ')) {
        
        spans.add(TextSpan(
          text: line.replaceAll(RegExp(r'^#+\s*'), '') + '\n',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.primary,
          ),
        ));
      } else if (line.startsWith('**') && line.endsWith('**')) {
        
        spans.add(TextSpan(
          text: line.replaceAll('**', '') + '\n',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.aiBubbleText,
          ),
        ));
      } else if (line.startsWith('- ') || line.startsWith('â€¢ ')) {
        
        spans.add(TextSpan(
          text: '  â€¢ ${line.substring(2)}\n',
          style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.aiBubbleText, height: 1.6),
        ));
      } else {
        
        spans.addAll(_buildLegalTermSpans(context, line, language, ref));
        spans.add(const TextSpan(text: '\n'));
      }
    }

    return RichText(text: TextSpan(children: spans));
  }

  
  List<InlineSpan> _buildLegalTermSpans(
      BuildContext context,
      String text,
      String language,
      WidgetRef ref,
      ) {
    
    const legalTerms = [
      'bail', 'injunction', 'affidavit', 'cognizable', 'non-cognizable',
      'FIR', 'PIL', 'writ', 'habeas corpus', 'mandamus', 'suo motu',
      'ex parte', 'prima facie', 'locus standi', 'contempt', 'subpoena',
      'indemnity', 'arbitration', 'mediation', 'liquidated damages',
      'force majeure', 'novation', 'estoppel', 'caveat', 'lien',
      'mortgage', 'easement', 'riparian', 'testator', 'intestate',
    ];

    
    final pattern = RegExp(
      r'\b(' + legalTerms.map((t) => RegExp.escape(t)).join('|') + r')\b',
      caseSensitive: false,
    );

    final spans = <InlineSpan>[];
    int lastEnd = 0;

    for (final match in pattern.allMatches(text)) {
      
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: GoogleFonts.poppins(
              fontSize: 14, color: AppTheme.aiBubbleText, height: 1.6),
        ));
      }

      
      final term = match.group(0)!;
      spans.add(TextSpan(
        text: term,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: AppTheme.primary, 
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.underline,
          decorationColor: AppTheme.primary.withOpacity(0.5), 
          height: 1.6,
        ),
        recognizer: TapGestureRecognizer()
          ..onTap = () => _showTermExplanation(context, term, language, ref),
      ));

      lastEnd = match.end;
    }

    
    if (lastEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastEnd),
        style: GoogleFonts.poppins(
            fontSize: 14, color: AppTheme.aiBubbleText, height: 1.6),
      ));
    }

    return spans;
  }

  void _showTermExplanation(
      BuildContext context, String term, String language, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => TermExplanationSheet(
        term: term,
        language: language,
      ),
    );
  }
}





class _SourcesChip extends StatelessWidget {
  final List<SourceClause> clauses;
  const _SourcesChip({required this.clauses});

  @override
  Widget build(BuildContext context) {
    final sources = clauses.map((c) => c.source).toSet().toList();
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 4),
      child: Wrap(
        spacing: 6,
        children: sources.take(3).map((source) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.08), 
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primary.withOpacity(0.2)), 
          ),
          child: Text(
            'ðŸ“š $source',
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: AppTheme.primary, 
              fontWeight: FontWeight.w600,
            ),
          ),
        )).toList(),
      ),
    );
  }
}