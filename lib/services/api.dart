import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// WordPress REST API client – network fail ho to aakhri cached data deta hai
/// (offline padhne ke liye).
class Api {
  Api._();
  static final Api instance = Api._();

  final _client = http.Client();
  static const _listFields =
      'id,date,link,title,excerpt,content,categories,featured_media,jetpack_featured_media_url,_links,_embedded';

  Future<List<Post>> posts({
    List<int> categories = const [],
    int page = 1,
    int perPage = 15,
    String? search,
    List<int> exclude = const [],
  }) async {
    final params = <String, String>{
      'per_page': '$perPage',
      'page': '$page',
      '_embed': 'wp:featuredmedia,wp:term,author',
      '_fields': _listFields,
    };
    if (categories.isNotEmpty) params['categories'] = categories.join(',');
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (exclude.isNotEmpty) params['exclude'] = exclude.join(',');
    final uri =
        Uri.parse('${AppConfig.apiBase}/posts').replace(queryParameters: params);
    final cacheable = search == null && page <= 2;
    final body = await _get(uri, cacheKey: cacheable ? uri.toString() : null,
        allowEmptyOn400: true);
    if (body == null) return [];
    final list = jsonDecode(body) as List;
    return list
        .map((e) => Post.fromWp(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Post> post(int id) async {
    final uri = Uri.parse('${AppConfig.apiBase}/posts/$id').replace(
        queryParameters: {'_embed': 'wp:featuredmedia,wp:term,author'});
    final body = await _get(uri, cacheKey: uri.toString());
    return Post.fromWp(Map<String, dynamic>.from(jsonDecode(body!) as Map));
  }

  /// Link (URL) se post kholna – notification / share link ke liye
  Future<Post?> postBySlug(String slug) async {
    final uri = Uri.parse('${AppConfig.apiBase}/posts').replace(queryParameters: {
      'slug': slug,
      '_embed': 'wp:featuredmedia,wp:term,author',
    });
    final body = await _get(uri);
    final list = jsonDecode(body!) as List;
    if (list.isEmpty) return null;
    return Post.fromWp(Map<String, dynamic>.from(list.first as Map));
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
    final body = await _get(uri, cacheKey: 'yt_$channelId');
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
  Future<String?> _get(Uri uri,
      {String? cacheKey, bool allowEmptyOn400 = false}) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final res = await _client.get(uri, headers: {
        'Accept': 'application/json, text/xml',
        'User-Agent': 'TKS-Android-App/1.0',
      }).timeout(const Duration(seconds: 20));
      if (res.statusCode == 200) {
        final body = utf8.decode(res.bodyBytes);
        if (cacheKey != null) await prefs.setString('c_$cacheKey', body);
        return body;
      }
      // page number zyada ho gaya (infinite scroll ka end)
      if (res.statusCode == 400 && allowEmptyOn400) return null;
      throw ApiException('सर्वर से जवाब नहीं मिला (${res.statusCode})');
    } catch (e) {
      if (cacheKey != null) {
        final cached = prefs.getString('c_$cacheKey');
        if (cached != null) return cached;
      }
      if (e is ApiException) rethrow;
      throw ApiException('इंटरनेट कनेक्शन जांचें');
    }
  }
}
