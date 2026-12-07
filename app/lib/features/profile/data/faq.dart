import 'package:studyfuel/features/browse/data/json_read.dart';

/// One question and its answer.
class FaqEntry {
  const FaqEntry({
    required this.id,
    required this.question,
    required this.answer,
  });

  factory FaqEntry.fromJson(Object? json) {
    final m = asMap(json, 'entry');
    return FaqEntry(
      id: m.req<int>('id'),
      question: m.req<String>('question'),
      answer: m.req<String>('answer'),
    );
  }

  final int id;
  final String question;
  final String answer;
}

/// A named group of entries (`GET /v1/faq`).
class FaqCategory {
  const FaqCategory({
    required this.id,
    required this.name,
    required this.entries,
  });

  factory FaqCategory.fromJson(Object? json) {
    final m = asMap(json, 'category');
    return FaqCategory(
      id: m.req<int>('id'),
      name: m.req<String>('name'),
      entries: m.list('entries', FaqEntry.fromJson),
    );
  }

  /// The whole response body `{"data": [...]}`.
  static List<FaqCategory> listFromBody(Object? body) =>
      asMap(body).list('data', FaqCategory.fromJson);

  final int id;
  final String name;
  final List<FaqEntry> entries;
}
