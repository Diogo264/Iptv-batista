import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/iptv_item.dart';
import '../services/xtream_service.dart';
import 'player_screen.dart';

class CatalogScreen extends StatefulWidget {
  final XtreamService service;
  const CatalogScreen({super.key, required this.service});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> with SingleTickerProviderStateMixin {
  late final TabController tabs;
  bool loading = true;
  String? error;
  List<IptvItem> live = [], movies = [], series = [];
  List<IptvCategory> liveCats = [], movieCats = [], seriesCats = [];
  String search = '';
  @override
  void initState() { super.initState(); tabs = TabController(length: 3, vsync: this); load(); }
  @override
  void dispose() { tabs.dispose(); super.dispose(); }

  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final results = await Future.wait([
        widget.service.categories('get_live_categories'), widget.service.items('get_live_streams', 'live'),
        widget.service.categories('get_vod_categories'), widget.service.items('get_vod_streams', 'movie'),
        widget.service.categories('get_series_categories'), widget.service.items('get_series', 'series'),
      ]);
      liveCats = results[0] as List<IptvCategory>; live = results[1] as List<IptvItem>;
      movieCats = results[2] as List<IptvCategory>; movies = results[3] as List<IptvItem>;
      seriesCats = results[4] as List<IptvCategory>; series = results[5] as List<IptvItem>;
    } catch (e) { error = e.toString().replaceFirst('Exception: ', ''); }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('IPTV BATISTA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)), actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))], bottom: TabBar(controller: tabs, tabs: const [Tab(text: 'AO VIVO', icon: Icon(Icons.live_tv)), Tab(text: 'FILMES', icon: Icon(Icons.movie)), Tab(text: 'SÉRIES', icon: Icon(Icons.tv))])),
    body: loading ? const Center(child: CircularProgressIndicator()) : error != null ? _errorView() : Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar no catálogo...', isDense: true), onChanged: (v) => setState(() => search = v.toLowerCase()))),
      Expanded(child: TabBarView(controller: tabs, children: [
        _list(live, liveCats, 'live'), _list(movies, movieCats, 'movie'), _list(series, seriesCats, 'series'),
      ])),
    ]),
  );

  Widget _errorView() => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off, size: 48), const SizedBox(height: 12), Text(error!, textAlign: TextAlign.center), const SizedBox(height: 16), FilledButton(onPressed: load, child: const Text('TENTAR NOVAMENTE'))])));

  Widget _list(List<IptvItem> items, List<IptvCategory> categories, String type) {
    final filtered = items.where((e) => e.name.toLowerCase().contains(search)).toList();
    if (filtered.isEmpty) return Center(child: Text(search.isEmpty ? 'Nenhum conteúdo disponível nesta categoria.' : 'Nenhum resultado encontrado.'));
    return RefreshIndicator(onRefresh: load, child: ListView.builder(padding: const EdgeInsets.only(bottom: 24), itemCount: filtered.length, itemBuilder: (context, index) {
      final item = filtered[index];
      return ListTile(leading: SizedBox(width: 54, height: 58, child: item.logo != null && item.logo!.startsWith('http') ? CachedNetworkImage(imageUrl: item.logo!, fit: BoxFit.contain, errorWidget: (_, __, ___) => const Icon(Icons.play_circle_outline)) : const Icon(Icons.play_circle_outline, size: 34, color: Color(0xFF9B7BFF))),
        title: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis), subtitle: Text(_categoryName(item.categoryId, categories)), trailing: const Icon(Icons.play_arrow_rounded), onTap: () {
          if (type == 'series') { _openSeries(item); return; }
          final url = widget.service.streamUrl(item, extension: type == 'live' ? 'ts' : 'mp4');
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerScreen(title: item.name, url: url)));
        });
    }));
  }
  Future<void> _openSeries(IptvItem item) async {
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
    try {
      final data = await widget.service.seriesInfo(item.id);
      if (mounted) Navigator.of(context).pop();
      final info = data['episodes'];
      final episodes = <Map<String, dynamic>>[];
      if (info is Map) { for (final season in info.values) { if (season is List) { for (final ep in season) { if (ep is Map) episodes.add(Map<String, dynamic>.from(ep)); } } } }
      if (!mounted) return;
      showModalBottomSheet(context: context, isScrollControlled: true, builder: (ctx) => SafeArea(child: SizedBox(height: MediaQuery.of(ctx).size.height * .72, child: Column(children: [Padding(padding: const EdgeInsets.all(16), child: Text(item.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))), Expanded(child: episodes.isEmpty ? const Center(child: Text('Nenhum episódio disponível.')) : ListView.builder(itemCount: episodes.length, itemBuilder: (_, i) { final ep = episodes[i]; final id = (ep['id'] ?? '').toString(); final title = (ep['title'] ?? ep['name'] ?? 'Episódio ${i + 1}').toString(); final ext = (ep['container_extension'] ?? 'mp4').toString(); return ListTile(title: Text(title), leading: const Icon(Icons.play_circle_outline), onTap: () { Navigator.of(ctx).pop(); Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerScreen(title: title, url: widget.service.episodeUrl(id, ext)))); }); } ))]))));
    } catch (e) { if (mounted) { Navigator.of(context).pop(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao abrir série: $e'))); } }
  }

  String _categoryName(String? id, List<IptvCategory> categories) {
    for (final category in categories) { if (category.id == id) return category.name; }
    return 'Outros';
  }
}
