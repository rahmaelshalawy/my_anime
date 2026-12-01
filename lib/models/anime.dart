/// One anime, as the app sees it.
/// The real API can send null for almost any field, so every field has a fallback.
class Anime {
  final String id;
  final String title;
  final String description;
  final String? averageRating; // Kitsu sends this as a String, e.g. "81.5"
  final int? episodeCount;
  final String? posterUrl;

  const Anime({
    required this.id,
    required this.title,
    required this.description,
    required this.averageRating,
    required this.episodeCount,
    required this.posterUrl,
  });

  /// What the UI shows for the rating.
  String get displayRating => averageRating ?? 'N/A';

  /// Never throws: a missing or wrong-typed field becomes a fallback.
  factory Anime.fromJson(Map<String, dynamic> json) {
    final attributes = _asMap(json['attributes']);
    final poster = _asMap(attributes['posterImage']);

    return Anime(
      id: _text(json['id']) ?? '',
      title: _text(attributes['canonicalTitle']) ?? 'Untitled',
      description: _text(attributes['synopsis']) ?? 'No description',
      averageRating: _text(attributes['averageRating']),
      episodeCount: _asInt(attributes['episodeCount']),
      posterUrl: _text(poster['medium']) ?? _text(poster['small']) ?? _text(poster['tiny']),
    );
  }
}

Map<String, dynamic> _asMap(dynamic value) =>
    value is Map<String, dynamic> ? value : const <String, dynamic>{};

/// Returns the text, or null when the value is missing, empty or not text.
String? _text(dynamic value) {
  if (value is num) return value.toString();
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
