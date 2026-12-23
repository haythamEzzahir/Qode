/// One part of a [Course]. Pages start at 1 and [endPage] is included.
class CoursePart {
  const CoursePart({
    required this.title,
    required this.summary,
    required this.startPage,
    required this.endPage,
  });

  factory CoursePart.fromJson(Map<String, dynamic> json) => CoursePart(
    title: json['title'] as String,
    summary: json['summary'] as String? ?? '',
    startPage: json['startPage'] as int,
    endPage: json['endPage'] as int,
  );

  final String title;

  /// What the student learns in this part. Can be empty.
  final String summary;
  final int startPage;
  final int endPage;

  Map<String, dynamic> toJson() => {
    'title': title,
    'summary': summary,
    'startPage': startPage,
    'endPage': endPage,
  };
}

/// A course read from a PDF and split into parts by the AI.
class Course {
  Course({
    required this.id,
    required this.title,
    required this.subject,
    required List<CoursePart> parts,
    required List<String> pages,
  }) : parts = List.unmodifiable(parts),
       pages = List.unmodifiable(pages);

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: json['id'] as String,
    title: json['title'] as String,
    subject: json['subject'] as String,
    parts: [
      for (final part in json['parts'] as List<dynamic>)
        CoursePart.fromJson(part as Map<String, dynamic>),
    ],
    pages: (json['pages'] as List<dynamic>).cast<String>(),
  );

  final String id;
  final String title;

  /// For example "Réseaux" or "Java".
  final String subject;
  final List<CoursePart> parts;

  /// The text of each page of the PDF.
  final List<String> pages;

  List<String> pagesOf(CoursePart part) =>
      pages.sublist(part.startPage - 1, part.endPage);

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subject': subject,
    'parts': [for (final part in parts) part.toJson()],
    'pages': pages,
  };
}
