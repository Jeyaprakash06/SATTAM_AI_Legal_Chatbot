

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants.dart';
import '../models/chat_models.dart';
import '../providers/chat_provider.dart';
import 'term_explanation_sheet.dart';

enum ClauseType { obligation, penalty, date, party, general }



ClauseType detectClauseType(String heading, String body) {
  final text = '${heading.toLowerCase()} ${body.toLowerCase()}';

  
  if (RegExp(
      r'\b(penalt|terminat|forfeit|breach|liquidat|fine|void|evict|damages|cancel|default)\b')
      .hasMatch(text)) {
    return ClauseType.penalty;
  }

  
  if (RegExp(
      r'\b(shall|must|obligat|duty|duties|responsibi|required to|agrees to|undertakes|payment|pay|maintain|comply|provide|ensure)\b')
      .hasMatch(text)) {
    return ClauseType.obligation;
  }

  
  if (RegExp(
      r'\b(date|duration|period|term|expir|renew|commenc|effective|deadline|schedule|month|year|day)\b')
      .hasMatch(text)) {
    return ClauseType.date;
  }

  
  if (RegExp(
      r'\b(party|parties|lessor|lessee|landlord|tenant|owner|buyer|seller|employer|employee|licensor|licensee|vendor|client|between)\b')
      .hasMatch(text)) {
    return ClauseType.party;
  }

  return ClauseType.general;
}




class ClauseTheme {
  final Color bg;
  final Color badge;
  final Color badgeText;
  final Color title;
  final Color border;
  final String label;

  const ClauseTheme({
    required this.bg,
    required this.badge,
    required this.badgeText,
    required this.title,
    required this.border,
    required this.label,
  });
}

ClauseTheme clauseThemeFor(ClauseType type) {
  switch (type) {
    case ClauseType.obligation:
      return const ClauseTheme(
        bg:        Color(0xFFFAECE7), 
        badge:     Color(0xFF993C1D), 
        badgeText: Color(0xFFFAECE7), 
        title:     Color(0xFF712B13), 
        border:    Color(0xFFF0997B), 
        label:     'OBLIGATION',
      );
    case ClauseType.penalty:
      return const ClauseTheme(
        bg:        Color(0xFFFCEBEB), 
        badge:     Color(0xFFA32D2D), 
        badgeText: Color(0xFFFCEBEB), 
        title:     Color(0xFF791F1F), 
        border:    Color(0xFFF09595), 
        label:     'PENALTY',
      );
    case ClauseType.date:
      return const ClauseTheme(
        bg:        Color(0xFFE1F5EE), 
        badge:     Color(0xFF0F6E56), 
        badgeText: Color(0xFFE1F5EE), 
        title:     Color(0xFF085041), 
        border:    Color(0xFF5DCAA5), 
        label:     'DATE',
      );
    case ClauseType.party:
      return const ClauseTheme(
        bg:        Color(0xFFE6F1FB), 
        badge:     Color(0xFF185FA5), 
        badgeText: Color(0xFFE6F1FB), 
        title:     Color(0xFF0C447C), 
        border:    Color(0xFF85B7EB), 
        label:     'PARTY',
      );
    case ClauseType.general:
      return const ClauseTheme(
        bg:        Color(0xFFF1EFE8), 
        badge:     Color(0xFF5F5E5A), 
        badgeText: Color(0xFFF1EFE8), 
        title:     Color(0xFF444441), 
        border:    Color(0xFFB4B2A9), 
        label:     'GENERAL',
      );
  }
}





class DocumentPreviewScreen extends ConsumerWidget {
  final LegalDocument document;

  const DocumentPreviewScreen({super.key, required this.document});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          document.filename,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Back to chat',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoCard(document: document)
              .animate()
              .fadeIn(duration: 300.ms)
              .slideY(begin: 0.1),

          const SizedBox(height: 16),

          _SectionCard(
            icon: 'ðŸ“',
            title: 'Plain Language Summary',
            child: Text(
              document.summary,
              style: GoogleFonts.poppins(
                  fontSize: 14, height: 1.6, color: Colors.black87),
            ),
          ).animate().fadeIn(delay: 100.ms),

          const SizedBox(height: 12),

          if (document.parties.isNotEmpty) ...[
            _SectionCard(
              icon: 'ðŸ‘¥',
              title: 'Parties Involved',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: document.parties
                    .map((p) => _TagChip(
                  text: p,
                  color: AppTheme.tagBlue,
                  textColor: AppTheme.primary,
                ))
                    .toList(),
              ),
            ).animate().fadeIn(delay: 150.ms),
            const SizedBox(height: 12),
          ],

          if (document.keyDates.isNotEmpty) ...[
            _SectionCard(
              icon: 'ðŸ“…',
              title: 'Important Dates',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: document.keyDates
                    .map((d) => _TagChip(
                  text: d,
                  color: const Color(0xFFE1F5EE),
                  textColor: const Color(0xFF085041),
                ))
                    .toList(),
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),
          ],

          if (document.obligations.isNotEmpty) ...[
            _SectionCard(
              icon: 'âš¡',
              title: 'Key Obligations',
              child: Column(
                children: document.obligations
                    .map((o) => _ObligationTile(obligation: o))
                    .toList(),
              ),
            ).animate().fadeIn(delay: 250.ms),
            const SizedBox(height: 12),
          ],

          if (document.extractedClauses.isNotEmpty) ...[
            _ClausesSection(
              clauses: document.extractedClauses,
              language: ref.read(currentLanguageProvider),
              onExplain: (heading, body) => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => TermExplanationSheet(
                  term: heading,
                  language: ref.read(currentLanguageProvider),
                  contextText: body,
                ),
              ),
            ).animate().fadeIn(delay: 300.ms),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}





class _ClausesSection extends StatelessWidget {
  final List<ExtractedClause> clauses;
  final String language;
  final void Function(String heading, String body) onExplain;

  const _ClausesSection({
    required this.clauses,
    required this.language,
    required this.onExplain,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        
        Row(
          children: [
            const Text('ðŸ“‹', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(
              'Extracted Clauses',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        
        _ClauseLegend(),

        const SizedBox(height: 10),

        
        ...clauses.map((clause) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _ClauseTile(
            clause: clause,
            language: language,
            onTap: onExplain,
          ),
        )),
      ],
    );
  }
}





class _ClauseLegend extends StatelessWidget {
  final _items = const [
    (ClauseType.obligation, 'Obligation'),
    (ClauseType.penalty,    'Penalty'),
    (ClauseType.date,       'Date/Duration'),
    (ClauseType.party,      'Party'),
    (ClauseType.general,    'General'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0E6ED)),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: _items.map((item) {
          final theme = clauseThemeFor(item.$1);
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: theme.badge,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 5),
              Text(
                item.$2,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}





class _ClauseTile extends StatefulWidget {
  final ExtractedClause clause;
  final String language;
  final void Function(String, String) onTap;

  const _ClauseTile({
    required this.clause,
    required this.language,
    required this.onTap,
  });

  @override
  State<_ClauseTile> createState() => _ClauseTileState();
}

class _ClauseTileState extends State<_ClauseTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final type  = detectClauseType(widget.clause.heading, widget.clause.body);
    final theme = clauseThemeFor(type);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: theme.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: theme.badge,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      theme.label,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: theme.badgeText,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  
                  Expanded(
                    child: Text(
                      widget.clause.heading,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: theme.title,
                      ),
                    ),
                  ),

                  
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: theme.badge,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),

          
          if (_isExpanded) ...[
            Divider(height: 1, color: theme.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.clause.body,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.6,
                      color: theme.title.withOpacity(0.85),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () =>
                          widget.onTap(widget.clause.heading, widget.clause.body),
                      icon: Icon(Icons.auto_awesome,
                          size: 15, color: theme.badge),
                      label: Text(
                        'Explain this clause',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: theme.badge,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: theme.badge.withOpacity(0.12),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}





class _InfoCard extends StatelessWidget {
  final LegalDocument document;
  const _InfoCard({required this.document});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(Icons.description, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.filename,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${document.numPages} Pages â€¢ ${document.documentType.toUpperCase()}',
                  style: GoogleFonts.poppins(
                      color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String icon;
  final String title;
  final Widget child;

  const _SectionCard(
      {required this.icon, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String text;
  final Color color;
  final Color textColor;

  const _TagChip(
      {required this.text, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
            fontSize: 12, color: textColor, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _ObligationTile extends StatelessWidget {
  final String obligation;
  const _ObligationTile({required this.obligation});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: AppTheme.accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              obligation,
              style: GoogleFonts.poppins(
                  fontSize: 13, height: 1.5, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}