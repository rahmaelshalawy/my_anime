import 'package:myanime_1/models/anime.dart';

/// One page of results, plus what we need to keep paging.
class AnimePage {
  final List<Anime> animes;
  final bool hasNext;
  final int? totalCount;

  const AnimePage({
    required this.animes,
    required this.hasNext,
    required this.totalCount,
  });

  factory AnimePage.fromJson(Map<String, dynamic> json) {
    final animes = <Anime>[];
    final data = json['data'];
    if (data is List) {
      for (final item in data) {
        if (item is! Map<String, dynamic>) continue;
        try {
          animes.add(Anime.fromJson(item));
        } catch (_) {
          // One broken item must never break the whole page: skip it.
        }
      }
    }

    final links = json['links'];
    final hasLinkNext = links is Map && links['next'] != null;
    final meta = json['meta'];
    final count = meta is Map ? meta['count'] : null;

    return AnimePage(
      animes: animes,
      // Stop when there is no next link, or when a page came back empty.
      hasNext: hasLinkNext && animes.isNotEmpty,
      totalCount: count is int ? count : null,
    );
  }
}
