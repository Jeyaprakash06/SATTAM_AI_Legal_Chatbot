

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants.dart';
import '../models/chat_models.dart';
import '../providers/chat_provider.dart';
















class ExplainParams {
  final String term;
  final String language;
  final String context;

  const ExplainParams({
    required this.term,
    required this.language,
    required this.context,
  });

  @override
  bool operator ==(Object other) =>
      other is ExplainParams &&
          other.term == term &&
          other.language == language &&
          other.context == context;

  @override
  int get hashCode => Object.hash(term, language, context);
}





final termExplanationProvider =
FutureProvider.family<TermExplanation, ExplainParams>((ref, params) async {
  final api = ref.read(apiServiceProvider);

  
  
  
  
  
  
  return api.explainTerm(
    term:     params.term,
    language: params.language,
    context:  params.context.isNotEmpty ? params.context : null,
  );
});





class TermExplanationSheet extends ConsumerWidget {
  final String term;
  final String language;
  final String? contextText;

  const TermExplanationSheet({
    super.key,
    required this.term,
    required this.language,
    this.contextText,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    
    
    
    final params = ExplainParams(
      term:     term,
      language: language,
      context:  contextText ?? '',
    );

    final explanationAsync = ref.watch(termExplanationProvider(params));

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            _buildHandle(),
            _buildHeader(context),
            const Divider(height: 1),
            Expanded(
              child: explanationAsync.when(
                loading: () => const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Analysing legal term...'),
                    ],
                  ),
                ),
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 40),
                        const SizedBox(height: 12),
                        Text(
                          'Could not load explanation.\nPlease try again.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (exp) => ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                  children: [
                    _Section(
                      icon: 'ðŸ’¡',
                      title: 'Simplified Meaning',
                      content: exp.explanation,
                    ).animate().fadeIn(duration: 300.ms),

                    if (exp.examples.isNotEmpty)
                      _ListSection(
                        icon: 'ðŸ“‹',
                        title: 'In Practice',
                        items: exp.examples,
                        chipColor: AppTheme.tagBlue,
                      ).animate().fadeIn(delay: 100.ms),

                    if (exp.relatedLaws.isNotEmpty)
                      _ListSection(
                        icon: 'âš–ï¸',
                        title: 'Relevant Laws',
                        items: exp.relatedLaws,
                        chipColor: AppTheme.primary.withOpacity(0.08),
                      ).animate().fadeIn(delay: 200.ms),

                    if (exp.relatedTerms.isNotEmpty)
                      _ListSection(
                        icon: 'ðŸ”—',
                        title: 'Related Terms',
                        items: exp.relatedTerms,
                        chipColor: AppTheme.primary.withOpacity(0.05),
                      ).animate().fadeIn(delay: 250.ms),

                    if (exp.caseReferences.isNotEmpty)
                      _ListSection(
                        icon: 'ðŸ“–',
                        title: 'Case References',
                        items: exp.caseReferences,
                        chipColor: AppTheme.primary.withOpacity(0.12),
                      ).animate().fadeIn(delay: 300.ms),

                    _buildWarning(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHandle() => Center(
    child: Container(
      margin: const EdgeInsets.only(top: 12),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );

  Widget _buildHeader(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    child: Row(
      children: [
        Expanded(
          child: Text(
            term,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: AppTheme.primary,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );

  Widget _buildWarning() => Container(
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppTheme.background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      'âš ï¸ Not legal advice. Consult a qualified lawyer for binding matters.',
      style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
    ),
  );
}





class _Section extends StatelessWidget {
  final String icon;
  final String title;
  final String content;

  const _Section(
      {required this.icon, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppTheme.primary)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(content,
              style: GoogleFonts.poppins(
                  fontSize: 14, color: Colors.black87, height: 1.5)),
        ],
      ),
    );
  }
}

class _ListSection extends StatelessWidget {
  final String icon;
  final String title;
  final List<String> items;
  final Color chipColor;

  const _ListSection(
      {required this.icon,
        required this.title,
        required this.items,
        required this.chipColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(title,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppTheme.primary)),
          ]),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map((item) => Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  color: chipColor,
                  borderRadius: BorderRadius.circular(12)),
              child: Text(item,
                  style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w500)),
            ))
                .toList(),
          ),
        ],
      ),
    );
  }
}