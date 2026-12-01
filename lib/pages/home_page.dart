import 'dart:async';

import 'package:flutter/material.dart';
import 'package:myanime_1/core/api_exception.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/anime_service.dart';
import 'package:myanime_1/services/favourites_service.dart';
import 'package:myanime_1/widgets/anime_card.dart';
import 'package:myanime_1/widgets/app_drawer.dart';
import 'package:myanime_1/widgets/status_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = AnimeService();
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  final List<Anime> _animes = [];

  /// A copy of the favourite IDs for the hearts on this screen.
  /// (Part C: this copy is what can go stale.)
  Set<String> _favouriteIds = {};

  int _nextPage = 0;
  bool _hasNext = true;
  bool _isLoading = false;

  /// Changes on every reset (new search, new filter, pull to refresh).
  /// Responses from an older reset are thrown away.
  int _generation = 0;

  String? _error;
  String _query = '';
  String? _status;

  @override
  void initState() {
    super.initState();
    debugPrint('Home: initState');
    _scrollController.addListener(_onScroll);
    _loadFavourites();
    _fetch(reset: true);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadFavourites() async {
    final ids = await FavouritesService.getIds();
    if (!mounted) return;
    setState(() => _favouriteIds = ids.toSet());
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    // Close to the bottom: load the next page.
    if (_scrollController.position.extentAfter < 400) {
      _fetch();
    }
  }

  /// Loads a page. reset: true starts again from page 1.
  Future<void> _fetch({bool reset = false}) async {
    // No double requests: while a page loads, scrolling does nothing.
    if (!reset && (_isLoading || !_hasNext)) return;

    final generation = reset ? ++_generation : _generation;
    final page = reset ? 0 : _nextPage;
    final query = _query;
    final status = _status;

    _isLoading = true;
    if (mounted) setState(() {});

    try {
      final result = await _service.fetchPage(page: page, text: query, status: status);
      if (!mounted || generation != _generation) return;

      setState(() {
        if (reset) _animes.clear();
        _animes.addAll(result.animes);
        _nextPage = page + 1;
        _hasNext = result.hasNext;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted || generation != _generation) return;
      if (_animes.isEmpty) {
        // Nothing on screen yet: show the error with a Retry button.
        setState(() => _error = e.message);
      } else {
        // Already showing results: a snackbar. Scrolling down again retries.
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (generation == _generation) {
        _isLoading = false;
        if (mounted) setState(() {});
      }
    }
  }

  Future<void> _toggleFavourite(Anime anime) async {
    final isNowFavourite = await FavouritesService.toggle(anime.id);
    if (!mounted) return;
    setState(() {
      if (isNowFavourite) {
        _favouriteIds.add(anime.id);
      } else {
        _favouriteIds.remove(anime.id);
      }
    });
  }

  void _onSearchChanged(String value) {
    setState(() {}); // refresh the clear button
    _searchDebounce?.cancel();
    // Wait a moment after typing stops, so we don't send a request per letter.
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      final query = value.trim();
      if (query == _query) return;
      _query = query;
      _fetch(reset: true);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchDebounce?.cancel();
    if (_query.isEmpty) {
      setState(() {});
      return;
    }
    _query = '';
    _fetch(reset: true);
  }

  void _onStatusSelected(String? value) {
    if (value == _status) return;
    _status = value;
    _fetch(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
        actions: [
          PopupMenuButton<String?>(
            tooltip: 'Filter by status',
            icon: const Icon(Icons.filter_list),
            onSelected: _onStatusSelected,
            itemBuilder: (_) => const [
              PopupMenuItem<String?>(value: null, child: Text('All')),
              PopupMenuItem<String?>(value: 'current', child: Text('Airing now')),
              PopupMenuItem<String?>(value: 'upcoming', child: Text('Upcoming')),
              PopupMenuItem<String?>(value: 'finished', child: Text('Finished')),
            ],
          ),
        ],
      ),
      drawer: const AppDrawer(current: AppPage.home),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search anime',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      ),
              ),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_animes.isEmpty) {
      if (_isLoading) return const Center(child: CircularProgressIndicator());
      if (_error != null) {
        return StatusView(message: _error!, onRetry: () => _fetch(reset: true));
      }
      final text = _query.isEmpty ? 'No anime found.' : 'No results for "$_query"';
      return Center(child: Text(text));
    }

    return RefreshIndicator(
      onRefresh: () => _fetch(reset: true),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(8),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                childAspectRatio: 0.45,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final anime = _animes[index];
                  return AnimeCard(
                    anime: anime,
                    isFavourite: _favouriteIds.contains(anime.id),
                    onFavouriteTap: () => _toggleFavourite(anime),
                  );
                },
                childCount: _animes.length,
              ),
            ),
          ),
          if (_isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
