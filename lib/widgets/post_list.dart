import 'dart:async';

import 'package:flutter/material.dart';

import '../models.dart';
import '../services/api.dart';
import 'common.dart';
import 'hero_slider.dart';

/// Kisi bhi section ki khabrein: pull-to-refresh + infinite scroll.
/// [withHero] = upar "मुख्य खबर" slider.
class PostList extends StatefulWidget {
  final List<String> slugs;
  final bool withHero;
  final String? search;
  const PostList(
      {super.key, this.slugs = const [], this.withHero = false, this.search});

  @override
  State<PostList> createState() => _PostListState();
}

class _PostListState extends State<PostList>
    with AutomaticKeepAliveClientMixin {
  final _posts = <Post>[];
  final _scroll = ScrollController();
  int _page = 1;
  bool _loading = false;
  bool _done = false;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load(refresh: true);
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 600) {
        _load();
      }
    });
  }

  @override
  void didUpdateWidget(covariant PostList old) {
    super.didUpdateWidget(old);
    if (old.search != widget.search) _load(refresh: true);
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading || (_done && !refresh)) return;
    setState(() {
      _loading = true;
      if (refresh) _error = null;
    });
    try {
      final page = refresh ? 1 : _page;
      final items = await Api.instance.posts(
          slugs: widget.slugs, page: page, search: widget.search);
      if (!mounted) return;
      setState(() {
        if (refresh) _posts.clear();
        final seen = _posts.map((e) => e.id).toSet();
        _posts.addAll(items.where((p) => !seen.contains(p.id)));
        _page = page + 1;
        _done = items.isEmpty;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_posts.isEmpty && _loading) return const ListSkeleton();
    if (_posts.isEmpty && _error != null) {
      return ErrorView(message: _error!, onRetry: () => _load(refresh: true));
    }
    if (_posts.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _load(refresh: true),
        child: ListView(children: const [
          SizedBox(height: 120),
          Center(child: Text('अभी इस सेक्शन में कोई खबर नहीं है')),
        ]),
      );
    }

    // Slider sirf "मुख्य खबर" dikhata hai; neeche ki list me SAARI khabrein
    // strict nayi-se-purani kram me rehti hain (slider wali bhi).
    final hero = widget.withHero
        ? _posts.where((p) => p.imageUrl != null).take(5).toList()
        : <Post>[];
    final rest = _posts;
    final extra = hero.isNotEmpty ? 2 : 0; // slider + "ताज़ा खबरें" heading

    return RefreshIndicator(
      color: Theme.of(context).colorScheme.secondary,
      onRefresh: () => _load(refresh: true),
      child: ListView.separated(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        itemCount: rest.length + 1 + extra,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          if (hero.isNotEmpty) {
            if (i == 0) return HeroSlider(posts: hero);
            if (i == 1) return const _LatestHeading();
            i -= 2;
          }
          if (i == rest.length) {
            if (_done) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: Text('— और खबरें नहीं —')),
              );
            }
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }
          final p = rest[i];
          if (i == 0 && hero.isEmpty) return BigPostCard(post: p);
          return PostCard(post: p);
        },
      ),
    );
  }
}

class _LatestHeading extends StatelessWidget {
  const _LatestHeading();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(children: [
          Container(width: 4, height: 20, color: const Color(0xFFD7261E)),
          const SizedBox(width: 8),
          Text('ताज़ा खबरें',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(width: 6),
          Text('(सबसे नई सबसे ऊपर)', style: Theme.of(context).textTheme.bodySmall),
        ]),
      );
}

/// Search ke liye debounce wala wrapper
class Debouncer {
  final Duration delay;
  Timer? _t;
  Debouncer([this.delay = const Duration(milliseconds: 500)]);
  void call(VoidCallback f) {
    _t?.cancel();
    _t = Timer(delay, f);
  }

  void dispose() => _t?.cancel();
}
