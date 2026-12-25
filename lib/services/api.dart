import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart' show Icons;

import '../config.dart';
import '../models.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// WordPress REST API client.
/// - Har request me cache-buster (`_ts`) jaata hai, taki website ka
///   LiteSpeed cache purani list na de.
/// - Khabrein hamesha nayi-se-purani (publish time) kram me.
/// - Network fail ho to aakhri saved data (offline padhne ke liye).
class Api {
  Api._();
  static final Api instance = Api._();

  final _client = http.Client();
  Map<String, _Cat>? _cats; // slug -> category

  /// App update ke baad purana cache saaf
  static Future<void> clearStaleCache() async {
    final p = await SharedPreferences.getInstance();
    if (p.getInt('cache_version') == AppConfig.cacheVersion) return;
    for (final k in p.getKeys().toList()) {
      if (k.startsWith('c_') || k.startsWith('cats_v')) {
        await p.remove(k);
      }
    }
    await p.setInt('cache_version', AppConfig.cacheVersion);
  }

  // ---------------- Categories (slug -> IDs, sub-categories samet) ----------------
  Future<Map<String, _Cat>> _categories({bool force = false}) async {
    if (_cats != null && !force) return _cats!;
    final p = await SharedPreferences.getInstance();
    final saved = p.getString('cats_v3');
    final savedAt = p.getInt('cats_v3_at') ?? 0;
    final fresh = DateTime.now().millisecondsSinceEpoch - savedAt <
        const Duration(hours: 6).inMilliseconds;
    String? body;
    if (saved != null && fresh && !force) {
      body = saved;
    } else {
      try {
        body = await _get(_uri('/categories', {
          'per_page': '100',
          '_fields': 'id,slug,parent,name,count',
        }));
        await p.setString('cats_v3', body!);
        await p.setInt('cats_v3_at', DateTime.now().millisecondsSinceEpoch);
      } catch (_) {
        body = saved;
      }
    }
    final map = <String, _Cat>{};
    if (body != null) {
      for (final e in jsonDecode(body) as List) {
        final c = _Cat(e['id'] as int, e['slug'] as String,
            (e['parent'] as int?) ?? 0, decodeHtml('${e['name']}'),
            (e['count'] as int?) ?? 0);
        map[c.slug] = c;
      }
    }
    _cats = map;
    return map;
  }

  /// Slugs ko category IDs me badlo (child categories bhi)
  Future<List<int>> idsFor(List<String> slugs) async {
    if (slugs.isEmpty) return const [];
    final cats = await _categories();
    final byParent = <int, List<_Cat>>{};
    for (final c in cats.values) {
      byParent.putIfAbsent(c.parent, () => []).add(c);
    }
    final out = <int>{};
    void addTree(int id) {
      if (!out.add(id)) return;
      for (final ch in byParent[id] ?? const <_Cat>[]) {
        addTree(ch.id);
      }
    }

    for (final s in slugs) {
      final c = cats[s];
      if (c != null) addTree(c.id);
    }
    if (out.isEmpty) {
      // naya category ho sakta hai – ek baar taaza list layen
      final fresh = await _categories(force: true);
      for (final s in slugs) {
        final c = fresh[s];
        if (c != null) out.add(c.id);
      }
    }
    return out.toList();
  }

  Future<String?> categoryName(int id) async {
    final cats = await _categories();
    for (final c in cats.values) {
      if (c.id == id) return c.name;
    }
    return null;
  }

  /// Website ki categories se home ke tabs. Naya pillar (top-level category)
  /// site par banate hi app me apne aap tab ban jaata hai – app update ki
  /// zaroorat nahi.
  Future<List<HomeSection>> homeSections({bool force = false}) async {
    final cats = await _categories(force: force);
    final byParent = <int, List<_Cat>>{};
    for (final c in cats.values) {
      byParent.putIfAbsent(c.parent, () => []).add(c);
    }
    int total(_Cat c) =>
        c.count + (byParent[c.id] ?? const <_Cat>[]).fold(0, (a, ch) => a + total(ch));
    final stateSlugs = {for (final s in Sections.states) ...s.slugs};
    final out = <HomeSection>[HomeSection(Sections.latest.title, '', const [])];
    final used = <String>{};
    void add(_Cat c) {
      if (used.contains(c.slug) || total(c) == 0) return;
      used.add(c.slug);
      final kids = (byParent[c.id] ?? const <_Cat>[])
          .where((k) => total(k) > 0)
          .map((k) => Section(k.name, [k.slug], Icons.label_outline))
          .toList();
      out.add(HomeSection(c.name, c.slug, kids));
    }

    for (final slug in Sections.preferredOrder) {
      final c = cats[slug];
      if (c != null && c.parent == 0) add(c);
    }
    // naye pillars – jo list me nahi hain, apne aap jud jaate hain
    final extra = cats.values
        .where((c) =>
            c.parent == 0 &&
            !stateSlugs.contains(c.slug) &&
            !Sections.hiddenSlugs.contains(c.slug))
        .toList()
      ..sort((a, b) => total(b).compareTo(total(a)));
    for (final c in extra) {
      add(c);
    }
    return out;
  }

  // ---------------- Posts ----------------
  Future<List<Post>> posts({
    List<String> slugs = const [],
    List<int> categoryIds = const [],
    int page = 1,
    int perPage = 12,
    String? search,
    List<int> exclude = const [],
    int? afterId,
  }) async {
    final ids = [...categoryIds, ...await idsFor(slugs)];
    if (slugs.isNotEmpty && ids.isEmpty) return []; // category site par nahi
    final params = <String, String>{
      'per_page': '$perPage',
      'page': '$page',
      'orderby': 'date',
      'order': 'desc',
      'status': 'publish',
      '_embed': 'wp:featuredmedia,wp:term,author',
    };
    if (ids.isNotEmpty) params['categories'] = ids.join(',');
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (exclude.isNotEmpty) params['exclude'] = exclude.join(',');
    final uri = _uri('/posts', params);
    final cacheKey =
        (search == null && page <= 2) ? 'c_posts_${ids.join('-')}_p$page' : null;
    final body = await _get(uri, cacheKey: cacheKey, allowEmptyOn400: true);
    if (body == null) return [];
    final list = (jsonDecode(body) as List)
        .map((e) => Post.fromWp(Map<String, dynamic>.from(e as Map)))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date)); // hamesha sabse nayi pehle
    return list;
  }

  Future<Post> post(int id) async {
    final body = await _get(
        _uri('/posts/$id', {'_embed': 'wp:featuredmedia,wp:term,author'}),
        cacheKey: 'c_post_$id');
    return Post.fromWp(Map<String, dynamic>.from(jsonDecode(body!) as Map));
  }

  Future<Post?> postBySlug(String slug) async {
    final body = await _get(_uri('/posts', {
      'slug': slug,
      '_embed': 'wp:featuredmedia,wp:term,author',
    }));
    final list = jsonDecode(body!) as List;
    if (list.isEmpty) return null;
    return Post.fromWp(Map<String, dynamic>.from(list.first as Map));
  }

  /// Website ka page (हमारे बारे में, प्राइवेसी पॉलिसी) – app ke andar dikhane ke liye
  Future<Post?> page(String slug) async {
    final body = await _get(
        _uri('/pages', {'slug': slug, '_embed': 'wp:featuredmedia'}),
        cacheKey: 'c_page_$slug');
    final list = jsonDecode(body!) as List;
    if (list.isEmpty) return null;
    return Post.fromWp(Map<String, dynamic>.from(list.first as Map));
  }

  /// Notification ke liye halki request: sirf id, date, title
  Future<List<Map<String, dynamic>>> latestLight(List<int> categoryIds,
      {int perPage = 5}) async {
    final params = <String, String>{
      'per_page': '$perPage',
      'orderby': 'date',
      'order': 'desc',
      '_fields': 'id,date,title,excerpt',
    };
    if (categoryIds.isNotEmpty) params['categories'] = categoryIds.join(',');
    final body = await _get(_uri('/posts', params));
    return (jsonDecode(body!) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  // ---------------- YouTube ----------------
  Future<List<Video>> videos() async {
    var channelId = AppConfig.youtubeChannelId;
    final prefs = await SharedPreferences.getInstance();
    if (channelId.isEmpty) {
      channelId = prefs.getString('yt_channel_id') ?? '';
    }
    if (channelId.isEmpty) {
      final res = await _client
          .get(Uri.parse('https://www.youtube.com/${AppConfig.youtubeHandle}'),
              headers: {'Accept-Language': 'en'})
          .timeout(const Duration(seconds: 15));
      final m = RegExp(r'"(?:channelId|externalId)":"(UC[\w-]{22})"')
              .firstMatch(res.body) ??
          RegExp(r'channel/(UC[\w-]{22})').firstMatch(res.body);
      if (m == null) throw ApiException('YouTube चैनल नहीं मिला');
      channelId = m.group(1)!;
      await prefs.setString('yt_channel_id', channelId);
    }
    final uri = Uri.parse(
        'https://www.youtube.com/feeds/videos.xml?channel_id=$channelId');
    final body = await _get(uri, cacheKey: 'c_yt_$channelId');
    final out = <Video>[];
    for (final e
        in RegExp(r'<entry>([\s\S]*?)</entry>').allMatches(body ?? '')) {
      final x = e.group(1)!;
      final id = RegExp(r'<yt:videoId>([^<]+)</yt:videoId>').firstMatch(x);
      final t = RegExp(r'<title>([^<]*)</title>').firstMatch(x);
      final p = RegExp(r'<published>([^<]+)</published>').firstMatch(x);
      if (id == null) continue;
      out.add(Video(
        id.group(1)!,
        decodeHtml(t?.group(1) ?? ''),
        DateTime.tryParse(p?.group(1) ?? '') ?? DateTime.now(),
      ));
    }
    return out;
  }

  // ---------------- helpers ----------------
  /// Har minute naya `_ts` – server/CDN cache bypass
  Uri _uri(String path, Map<String, String> params) {
    final ts = DateTime.now().millisecondsSinceEpoch ~/ 30000;
    return Uri.parse('${AppConfig.apiBase}$path')
        .replace(queryParameters: {...params, '_ts': '$ts'});
  }

  Future<String?> _get(Uri uri,
      {String? cacheKey, bool allowEmptyOn400 = false}) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final res = await _client.get(uri, headers: {
        'Accept': 'application/json, text/xml',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'User-Agent': 'TKS-Android-App/1.1',
      }).timeout(const Duration(seconds: 25));
      if (res.statusCode == 200) {
        final body = utf8.decode(res.bodyBytes);
        if (cacheKey != null) await prefs.setString(cacheKey, body);
        return body;
      }
      if (res.statusCode == 400 && allowEmptyOn400) return null;
      throw ApiException('सर्वर से जवाब नहीं मिला (${res.statusCode})');
    } catch (e) {
      if (cacheKey != null) {
        final cached = prefs.getString(cacheKey);
        if (cached != null) return cached;
      }
      if (e is ApiException) rethrow;
      throw ApiException('इंटरनेट कनेक्शन जांचें');
    }
  }
}

class _Cat {
  final int id;
  final String slug;
  final int parent;
  final String name;
  final int count;
  _Cat(this.id, this.slug, this.parent, this.name, this.count);
}

/// Home screen ka ek pillar (website ki top-level category)
class HomeSection {
  final String title;
  final String slug; // '' = ताज़ा
  final List<Section> children; // sub-categories (chips)
  HomeSection(this.title, this.slug, this.children);
  bool get isLatest => slug.isEmpty;
}
