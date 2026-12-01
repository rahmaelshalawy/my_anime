import 'package:flutter/material.dart';
import 'package:myanime_1/core/api_exception.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/anime_service.dart';
import 'package:myanime_1/services/favourites_service.dart';
import 'package:myanime_1/widgets/anime_card.dart';
import 'package:myanime_1/widgets/app_drawer.dart';
import 'package:myanime_1/widgets/status_view.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  final _service = AnimeService();

  List<Anime> _animes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final ids = await FavouritesService.getIds();
      // ONE request for all favourites (not one request per anime).
      final fetched = ids.isEmpty ? <Anime>[] : await _service.fetchByIds(ids);
      if (!mounted) return;

      // Keep the order the user added them in.
      final byId = {for (final anime in fetched) anime.id: anime};
      setState(() {
        _animes = [for (final id in ids) if (byId.containsKey(id)) byId[id]!];
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Removes it from the list right away, then saves the change.
  Future<void> _remove(Anime anime) async {
    setState(() => _animes = _animes.where((a) => a.id != anime.id).toList());
    await FavouritesService.remove(anime.id);
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return StatusView(message: _error!, onRetry: _load);
    if (_animes.isEmpty) return const Center(child: Text('No favourites yet'));

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        childAspectRatio: 0.45,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _animes.length,
      itemBuilder: (context, index) {
        final anime = _animes[index];
        return AnimeCard(
          anime: anime,
          isFavourite: true,
          onFavouriteTap: () => _remove(anime),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      drawer: const AppDrawer(current: AppPage.favourites),
      body: _buildBody(),
    );
  }
}
