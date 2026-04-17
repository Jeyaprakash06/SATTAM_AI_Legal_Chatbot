

enum MessageRole { user, assistant, system }

class ChatMessage {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime timestamp;
  final List<String> recommendedQuestions;
  final List<SourceClause> sourceClauses;
  final double confidence;
  final bool isLoading;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.recommendedQuestions = const [],
    this.sourceClauses = const [],
    this.confidence = 0.0,
    this.isLoading = false,
  });

  ChatMessage copyWith({
    String? content,
    bool? isLoading,
    List<String>? recommendedQuestions,
    List<SourceClause>? sourceClauses,
    double? confidence,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      content: content ?? this.content,
      timestamp: timestamp,
      recommendedQuestions: recommendedQuestions ?? this.recommendedQuestions,
      sourceClauses: sourceClauses ?? this.sourceClauses,
      confidence: confidence ?? this.confidence,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['message_id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      role: json['role'] == 'user' ? MessageRole.user : MessageRole.assistant,
      content: json['content'] ?? json['answer'] ?? json['text'] ?? '',
      timestamp: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}





class SourceClause {
  final String text;
  final String source;
  final double score;

  const SourceClause({required this.text, required this.source, this.score = 0.0});

  factory SourceClause.fromJson(Map<String, dynamic> json) {
    return SourceClause(
      text: json['text'] ?? '',
      source: json['source'] ?? '',
      score: double.tryParse(json['score']?.toString() ?? '0') ?? 0.0,
    );
  }
}





class ChatSession {
  final String sessionId;
  final String userId;
  final String language;
  final String? documentId;
  final DateTime createdAt;
  final String greeting;

  const ChatSession({
    required this.sessionId,
    required this.userId,
    required this.language,
    this.documentId,
    required this.createdAt,
    required this.greeting,
  });
}







class LegalDocument {
  final String documentId;
  final String filename;
  final String documentType;
  final int numPages;
  final String summary;
  final List<ExtractedClause> extractedClauses;
  final List<String> parties;
  final List<String> keyDates;
  final List<String> obligations;
  final List<String> recommendedQuestions;
  final String language;

  const LegalDocument({
    required this.documentId,
    required this.filename,
    required this.documentType,
    required this.numPages,
    required this.summary,
    required this.extractedClauses,
    required this.parties,
    required this.keyDates,
    required this.obligations,
    required this.recommendedQuestions,
    required this.language,
  });

  factory LegalDocument.fromJson(Map<String, dynamic> json) {
    return LegalDocument(
      documentId:   json['document_id'] ?? '',
      filename:     json['filename'] ?? 'Uploaded Document',
      documentType: json['document_type'] ?? 'Legal Document',
      numPages:     (json['num_pages'] as num?)?.toInt() ?? 1,
      summary:      json['summary'] ?? 'No summary available.',
      extractedClauses: (json['extracted_clauses'] as List<dynamic>? ?? [])
          .map((c) => ExtractedClause.fromJson(c as Map<String, dynamic>))
          .toList(),
      
      parties:     List<String>.from(json['parties_involved'] ?? json['parties'] ?? []),
      
      keyDates:    List<String>.from(json['important_dates'] ?? json['key_dates'] ?? []),
      
      obligations: List<String>.from(json['key_obligations'] ?? json['obligations'] ?? []),
      
      recommendedQuestions: List<String>.from(
          json['questions'] ?? json['recommended_questions'] ?? []),
      language: json['language'] ?? 'en',
    );
  }
}

class ExtractedClause {
  final String heading;
  final String body;

  const ExtractedClause({required this.heading, required this.body});

  factory ExtractedClause.fromJson(Map<String, dynamic> json) {
    return ExtractedClause(
      heading: json['heading'] ?? '',
      body:    json['body'] ?? '',
    );
  }
}





class TermExplanation {
  final String term;
  final String explanation;
  final List<String> examples;
  final List<String> relatedLaws;
  final List<String> relatedTerms;
  final List<String> caseReferences;

  const TermExplanation({
    required this.term,
    required this.explanation,
    required this.examples,
    required this.relatedLaws,
    required this.relatedTerms,
    required this.caseReferences,
  });

  factory TermExplanation.fromJson(Map<String, dynamic> json) {
    return TermExplanation(
      term:           json['term'] ?? '',
      explanation:    json['explanation'] ?? '',
      examples:       List<String>.from(json['examples'] ?? []),
      relatedLaws:    List<String>.from(json['related_laws'] ?? []),
      relatedTerms:   List<String>.from(json['related_terms'] ?? []),
      caseReferences: List<String>.from(json['case_references'] ?? []),
    );
  }
}