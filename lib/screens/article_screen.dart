import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../models.dart';
import '../services/api.dart';
import '../services/settings.dart';
import '../services/tts.dart';
import '../widgets/common.dart';

class ArticleScreen extends StatefulWidget {
  final Post post;
  const ArticleScreen({super.key, required this.post});
  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  late Post _post = widget.post;
  List<Post> _related = [];
  late final TtsService _tts;

  @override
  void initState() {
    super.initState();
    _tts = context.read<TtsService>();
    if (!_post.hasContent) {
      Api.instance.post(_post.id).then((p) {
        if (mounted) setState(() => _post = p);
      }).catchError((_) {});
    }
    Api.instance
        .posts(
            categoryIds: _post.categoryIds.take(1).toList(),
            perPage: 6,
            exclude: [_post.id])
        .then((r) {
      if (mounted) setState(() => _related = r.take(5).toList());
    }).catchError((_) {});
  }

  @override
  void dispose() {
    if (_tts.currentPostId == widget.post.id) _tts.stop();
    super.dispose();
  }

  Future<bool> _onLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (uri.host.contains('thekhabarsabha.com')) {
      final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      if (segs.length == 1) {
        final p = await Api.instance.postBySlug(segs.first).catchError((_) => null);
        if (p != null && mounted) {
          openPost(context, p);
          return true;
        }
      }
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    return true;
  }

  void _listen() {
    final s = context.read<SettingsModel>();
    final tts = context.read<TtsService>();
    if (tts.currentPostId == _post.id) {
      if (tts.playing) {
        tts.pause();
      } else {
        tts.resume(s.ttsRate);
      }
    } else {
      tts.play(_post.id, _post.title, _post.plainText, s.ttsRate);
    }
  }

  void _fontSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Consumer<SettingsModel>(
        builder: (ctx, s, _) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('अक्षर का आकार',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            Row(children: [
              IconButton.filledTonal(
                  onPressed: () => s.bumpFont(-0.1),
                  icon: const Text('अ-', style: TextStyle(fontSize: 14))),
              Expanded(
                child: Slider(
                  value: s.fontScale,
                  min: 0.8,
                  max: 1.6,
                  divisions: 8,
                  label: '${(s.fontScale * 100).round()}%',
                  onChanged: s.setFont,
                ),
              ),
              IconButton.filledTonal(
                  onPressed: () => s.bumpFont(0.1),
                  icon: const Text('अ+', style: TextStyle(fontSize: 20))),
            ]),
            Text('नमूना: खबरों से आगे, बदलाव की दिशा में',
                style: TextStyle(fontSize: 17 * s.fontScale)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    final tts = context.watch<TtsService>();
    final saved = context.watch<BookmarksModel>().isSaved(_post.id);
    final t = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final listeningThis = tts.currentPostId == _post.id;
    final body = 17.0 * s.fontScale;

    return Scaffold(
      appBar: AppBar(
        title: const Wordmark(size: 18),
        actions: [
          IconButton(
              tooltip: 'अक्षर छोटा/बड़ा',
              icon: const Icon(Icons.text_fields),
              onPressed: _fontSheet),
          IconButton(
              tooltip: 'सेव करें',
              icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
              onPressed: () {
                context.read<BookmarksModel>().toggle(_post);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(saved
                        ? 'सेव्ड से हटाया गया'
                        : 'सेव हो गया – ऑफलाइन भी पढ़ सकते हैं'),
                    duration: const Duration(seconds: 2)));
              }),
          IconButton(
              tooltip: 'शेयर',
              icon: const Icon(Icons.share),
              onPressed: () => sharePost(_post)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppConfig.red,
        foregroundColor: Colors.white,
        onPressed: _listen,
        icon: Icon(listeningThis && tts.playing
            ? Icons.pause
            : Icons.headphones),
        label: Text(listeningThis && tts.playing
            ? 'रोकें'
            : (listeningThis && tts.paused ? 'जारी रखें' : 'खबर सुनें')),
      ),
      bottomNavigationBar: listeningThis
          ? Material(
              color: dark ? const Color(0xFF111827) : Colors.white,
              elevation: 6,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  child: Row(children: [
                    const Icon(Icons.graphic_eq, color: AppConfig.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tts.playing ? 'खबर सुनाई जा रही है…' : 'रुकी हुई',
                                style: t.labelLarge),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                                value: tts.progress,
                                color: AppConfig.red,
                                minHeight: 3),
                          ]),
                    ),
                    IconButton(
                        tooltip: 'बंद करें',
                        icon: const Icon(Icons.stop_circle_outlined),
                        onPressed: tts.stop),
                  ]),
                ),
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          if (_post.imageUrl != null)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: NetImage(_post.imageUrl, radius: BorderRadius.zero),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CategoryTag(_post.categoryName),
              const SizedBox(height: 10),
              Text(_post.title,
                  style: TextStyle(
                      fontSize: 24 * s.fontScale,
                      height: 1.35,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(spacing: 12, runSpacing: 4, children: [
                _meta(Icons.schedule, timeAgo(_post.date), t),
                _meta(Icons.menu_book_outlined,
                    '${_post.readMinutes} मिनट में पढ़ें', t),
                if (_post.author.isNotEmpty)
                  _meta(Icons.person_outline, _post.author, t),
              ]),
              const SizedBox(height: 14),
              ShareBar(post: _post),
              const SizedBox(height: 12),
              Container(
                height: 3,
                width: 64,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [
                    AppConfig.saffron,
                    Colors.white,
                    AppConfig.green
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              if (!_post.hasContent)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                HtmlWidget(
                  _post.content,
                  textStyle: TextStyle(fontSize: body, height: 1.75),
                  onTapUrl: _onLink,
                  customStylesBuilder: (el) {
                    switch (el.localName) {
                      case 'h2':
                        return {'font-size': '${body * 1.25}px', 'margin': '18px 0 8px'};
                      case 'h3':
                        return {'font-size': '${body * 1.12}px', 'margin': '14px 0 6px'};
                      case 'p':
                        return {'margin': '0 0 14px 0'};
                      case 'figcaption':
                        return {'font-size': '${body * 0.8}px', 'color': '#888'};
                      case 'a':
                        return {'color': dark ? '#8FB0FF' : '#0B1F4B'};
                      case 'blockquote':
                        return {
                          'border-left': '4px solid #D7261E',
                          'padding-left': '12px',
                          'margin': '12px 0',
                          'font-style': 'italic'
                        };
                    }
                    return null;
                  },
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => launchUrl(Uri.parse(_post.link),
                    mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.open_in_browser),
                label: const Text('वेबसाइट पर देखें'),
              ),
              const SizedBox(height: 6),
              Text(AppConfig.slogan,
                  style: t.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
            ]),
          ),
          if (_related.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
              child: Row(children: [
                Container(width: 4, height: 20, color: AppConfig.red),
                const SizedBox(width: 8),
                Text('ये भी पढ़ें',
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              ]),
            ),
            for (final r in _related)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: PostCard(post: r),
              ),
          ],
        ],
      ),
    );
  }

  Widget _meta(IconData i, String text, TextTheme t) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(i, size: 14, color: t.bodySmall?.color),
          const SizedBox(width: 4),
          Text(text, style: t.bodySmall),
        ],
      );
}
