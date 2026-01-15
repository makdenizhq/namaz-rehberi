class LibraryItem {
  final String title;
  final String originalText;
  final String translation;
  final String description;

  LibraryItem({
    required this.title,
    required this.originalText,
    required this.translation,
    required this.description,
  });
}

class Hadith extends LibraryItem {
  final String source;
  Hadith({
    required super.title,
    required super.originalText,
    required super.translation,
    required super.description,
    required this.source,
  });
}

class EsmaUlHusna extends LibraryItem {
  final int order;
  EsmaUlHusna({
    required this.order,
    required super.title,
    required super.originalText,
    required super.translation,
    required super.description,
  });
}
