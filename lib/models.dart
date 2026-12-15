/// WordPress post model
class Post {
  final int id;
  final String title;
  final String excerpt;
  final String content;
  final String link;
  final DateTime date;
  final String? imageUrl; // bada image (detail / hero)
  final String? thumbUrl; // chhota image (list)
  final String? imageAlt;
  final List<int> categoryIds;
  final String categoryName;
  final String author;

  Post({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.content,
    required this.link,
    required this.date,
    this.imageUrl,
    this.thumbUrl,
    this.imageAlt,
    this.categoryIds = const [],
    this.categoryName = '',
    this.author = '',
  });

  factory Post.fromWp(Map<String, dynamic> j) {
    String? img, thumb, alt;
    String catName = '';
    String author = '';
    final emb = j['_embedded'];
    if (emb is Map) {
      final fm = emb['wp:featuredmedia'];
      if (fm is List && fm.isNotEmpty && fm[0] is Map) {
        final m = fm[0] as Map;
        img = m['source_url'] as String?;
        alt = m['alt_text'] as String?;
        final sizes = (m['media_details'] is Map)
            ? (m['media_details'] as Map)['sizes']
            : null;
        if (sizes is Map) {
          String? pick(String k) =>
              sizes[k] is Map ? sizes[k]['source_url'] as String? : null;
          thumb = pick('medium_large') ?? pick('medium') ?? img;
          img = pick('large') ?? pick('1536x1536') ?? img;
        }
      }
      final terms = emb['wp:term'];
      if (terms is List && terms.isNotEmpty && terms[0] is List) {
        final cats = terms[0] as List;
        if (cats.isNotEmpty && cats[0] is Map) {
          catName = decodeHtml(cats[0]['name']?.toString() ?? '');
        }
      }
      final au = emb['author'];
      if (au is List && au.isNotEmpty && au[0] is Map) {
        author = au[0]['name']?.toString() ?? '';
      }
    }
    // jetpack / other plugins fallback
    img ??= j['jetpack_featured_media_url'] as String?;
    // featured image private ho to khabar ke andar ki pehli photo
    img ??= _firstImage(_rendered(j['content']));
    thumb ??= img;

    return Post(
      id: j['id'] as int,
      title: decodeHtml(_rendered(j['title'])),
      excerpt: stripHtml(_rendered(j['excerpt'])),
      content: _rendered(j['content']),
      link: j['link']?.toString() ?? '',
      date: DateTime.tryParse(j['date']?.toString() ?? '') ?? DateTime.now(),
      imageUrl: (img != null && img.isNotEmpty) ? img : null,
      thumbUrl: (thumb != null && thumb.isNotEmpty) ? thumb : null,
      imageAlt: alt,
      categoryIds:
          (j['categories'] as List?)?.map((e) => e as int).toList() ?? const [],
      categoryName: catName,
      author: author,
    );
  }

  /// Bookmark/offline ke liye apna compact JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'excerpt': excerpt,
        'content': content,
        'link': link,
        'date': date.toIso8601String(),
        'imageUrl': imageUrl,
        'thumbUrl': thumbUrl,
        'imageAlt': imageAlt,
        'categoryIds': categoryIds,
        'categoryName': categoryName,
        'author': author,
      };

  factory Post.fromJson(Map<String, dynamic> j) => Post(
        id: j['id'] as int,
        title: j['title'] ?? '',
        excerpt: j['excerpt'] ?? '',
        content: j['content'] ?? '',
        link: j['link'] ?? '',
        date: DateTime.tryParse(j['date'] ?? '') ?? DateTime.now(),
        imageUrl: j['imageUrl'],
        thumbUrl: j['thumbUrl'],
        imageAlt: j['imageAlt'],
        categoryIds:
            (j['categoryIds'] as List?)?.map((e) => e as int).toList() ?? [],
        categoryName: j['categoryName'] ?? '',
        author: j['author'] ?? '',
      );

  bool get hasContent => content.trim().isNotEmpty;

  /// TTS ke liye saaf text
  String get plainText => stripHtml(content);

  int get readMinutes {
    final words = plainText.split(RegExp(r'\s+')).length;
    return (words / 200).ceil().clamp(1, 60);
  }
}

class Video {
  final String id;
  final String title;
  final DateTime published;
  Video(this.id, this.title, this.published);
  String get thumb => 'https://i.ytimg.com/vi/$id/hqdefault.jpg';
  String get url => 'https://www.youtube.com/watch?v=$id';
}

String? _firstImage(String html) {
  final m = RegExp(r"""<img[^>]+(?:data-src|src)=["']([^"']+)["']""",
          caseSensitive: false)
      .firstMatch(html);
  final u = m?.group(1);
  if (u == null || !u.startsWith('http') || u.contains('data:image')) return null;
  return u;
}

String _rendered(dynamic v) {
  if (v is Map) return v['rendered']?.toString() ?? '';
  return v?.toString() ?? '';
}

String decodeHtml(String s) {
  const map = {
    '&amp;': '&',
    '&quot;': '"',
    '&#039;': "'",
    '&#39;': "'",
    '&apos;': "'",
    '&lt;': '<',
    '&gt;': '>',
    '&nbsp;': ' ',
    '&hellip;': '…',
    '&#8216;': '‘',
    '&#8217;': '’',
    '&#8220;': '“',
    '&#8221;': '”',
    '&#8211;': '–',
    '&#8212;': '—',
    '&#8230;': '…',
    '&#038;': '&',
  };
  var out = s;
  map.forEach((k, v) => out = out.replaceAll(k, v));
  out = out.replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
    final code = int.tryParse(m.group(1)!);
    return code == null ? m.group(0)! : String.fromCharCode(code);
  });
  out = out.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (m) {
    final code = int.tryParse(m.group(1)!, radix: 16);
    return code == null ? m.group(0)! : String.fromCharCode(code);
  });
  return out;
}

String stripHtml(String html) {
  var s = html
      .replaceAll(RegExp(r'<(script|style|figure|iframe)[^>]*>[\s\S]*?</\1>',
          caseSensitive: false), ' ')
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</(p|h[1-6]|li|div)>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '');
  s = decodeHtml(s);
  s = s.replaceAll(RegExp(r'[ \t]+'), ' ').replaceAll(RegExp(r'\n\s*\n+'), '\n');
  return s.trim();
}

String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'अभी';
  if (diff.inMinutes < 60) return '${diff.inMinutes} मिनट पहले';
  if (diff.inHours < 24) return '${diff.inHours} घंटे पहले';
  if (diff.inDays < 7) return '${diff.inDays} दिन पहले';
  const months = [
    'जनवरी', 'फरवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
    'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}
