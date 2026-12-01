import 'package:flutter_test/flutter_test.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/models/anime_page.dart';

void main() {
  test('an upcoming anime with null fields does not crash', () {
    final anime = Anime.fromJson({
      'id': '42',
      'attributes': {
        'canonicalTitle': 'Upcoming One',
        'averageRating': null,
        'coverImage': null,
        'posterImage': null,
        'synopsis': '',
        'episodeCount': null,
      },
    });

    expect(anime.id, '42');
    expect(anime.displayRating, 'N/A');
    expect(anime.posterUrl, isNull);
    expect(anime.description, 'No description');
    expect(anime.episodeCount, isNull);
  });

  test('averageRating stays a String and episodeCount is an int', () {
    final anime = Anime.fromJson({
      'id': '1',
      'attributes': {'averageRating': '81.5', 'episodeCount': 12},
    });

    expect(anime.displayRating, '81.5');
    expect(anime.episodeCount, 12);
  });

  test('paging stops when the response has no links.next', () {
    final page = AnimePage.fromJson({
      'data': [
        {'id': '1', 'attributes': {}},
      ],
      'links': {'first': 'x'},
      'meta': {'count': 1},
    });

    expect(page.hasNext, isFalse);
    expect(page.totalCount, 1);
  });

  test('a broken item is skipped and the rest of the page loads', () {
    final page = AnimePage.fromJson({
      'data': [
        'not a map',
        {'id': '1', 'attributes': {}},
      ],
      'links': {'next': 'x'},
    });

    expect(page.animes.length, 1);
    expect(page.hasNext, isTrue);
  });
}
