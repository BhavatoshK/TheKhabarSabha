import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../models.dart';
import '../screens/article_screen.dart';
import '../services/settings.dart';

/// "THE खबरसभा" wordmark (logo jaisa)
class Wordmark extends StatelessWidget {
  final double size;
  const Wordmark({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final main = dark ? Colors.white : AppConfig.navy;
    final accent = dark ? AppConfig.redOnDark : AppConfig.red;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 4,
        height: size * 1.2,
        margin: const EdgeInsets.only(right: 8),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppConfig.saffron, Colors.white, AppConfig.green],
          ),
        ),
      ),
      Text('THE ',
          style: TextStyle(
              fontSize: size * 0.55,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: main)),
      Text('खबर',
          style: TextStyle(
              fontSize: size, fontWeight: FontWeight.w800, color: main)),
      Text('सभा',
          style: TextStyle(
              fontSize: size, fontWeight: FontWeight.w800, color: accent)),
    ]);
  }
}

class NetImage extends StatelessWidget {
  final String? url;
  final double? height;
  final double? width;
  final BorderRadius radius;
  const NetImage(this.url,
      {super.key,
      this.height,
      this.width,
      this.radius = const BorderRadius.all(Radius.circular(10))});

  @override
  Widget build(BuildContext context) {
    final ph = Container(
      height: height,
      width: width,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: const Icon(Icons.newspaper, color: Colors.black26),
    );
    if (url == null) return ClipRRect(borderRadius: radius, child: ph);
    return ClipRRect(
      borderRadius: radius,
      child: CachedNetworkImage(
        imageUrl: url!,
        height: height,
        width: width,
        fit: BoxFit.cover,
        placeholder: (_, __) => ph,
        errorWidget: (_, __, ___) => ph,
      ),
    );
  }
}

class CategoryTag extends StatelessWidget {
  final String text;
  const CategoryTag(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
          color: AppConfig.red, borderRadius: BorderRadius.circular(4)),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

void openPost(BuildContext context, Post p) {
  Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => ArticleScreen(post: p)));
}

String shareText(Post p) =>
    '${p.title}\n\n${p.link}\n\n📲 The Khabar Sabha ऐप: ${AppConfig.playStoreUrl}';

void sharePost(Post p) {
  Share.share(shareText(p), subject: p.title);
}

/// Khabar ke title ke neeche: WhatsApp, Facebook, Telegram, X, लिंक कॉपी, और
class ShareBar extends StatelessWidget {
  final Post post;
  const ShareBar({super.key, required this.post});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final text = Uri.encodeComponent(shareText(post));
    final link = Uri.encodeComponent(post.link);
    final title = Uri.encodeComponent(post.title);
    Widget btn(IconData icon, Color color, String label, VoidCallback onTap) =>
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Tooltip(
            message: label,
            child: InkResponse(
              onTap: onTap,
              radius: 24,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: color,
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(height: 3),
                Text(label, style: const TextStyle(fontSize: 10.5)),
              ]),
            ),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        btn(Icons.chat_rounded, const Color(0xFF25D366), 'WhatsApp',
            () => _open('https://wa.me/?text=$text')),
        btn(Icons.facebook, const Color(0xFF1877F2), 'Facebook',
            () => _open('https://www.facebook.com/sharer/sharer.php?u=$link')),
        btn(Icons.telegram, const Color(0xFF229ED9), 'Telegram',
            () => _open('https://t.me/share/url?url=$link&text=$title')),
        btn(Icons.alternate_email, Colors.black87, 'X',
            () => _open('https://x.com/intent/post?text=$title&url=$link')),
        btn(Icons.link, Colors.blueGrey, 'लिंक कॉपी', () {
          Clipboard.setData(ClipboardData(text: post.link));
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('लिंक कॉपी हो गया'),
              duration: Duration(seconds: 2)));
        }),
        btn(Icons.share, AppConfig.red, 'और', () => sharePost(post)),
      ]),
    );
  }
}

/// List me ek khabar ka card
class PostCard extends StatelessWidget {
  final Post post;
  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final saved = context.watch<BookmarksModel>().isSaved(post.id);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => openPost(context, post),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CategoryTag(post.categoryName),
                    const SizedBox(height: 6),
                    Text(post.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700, height: 1.35)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Icon(Icons.schedule, size: 13, color: t.bodySmall?.color),
                      const SizedBox(width: 4),
                      Text(timeAgo(post.date), style: t.bodySmall),
                      const Spacer(),
                      _MiniIcon(
                          saved ? Icons.bookmark : Icons.bookmark_border,
                          () => context.read<BookmarksModel>().toggle(post)),
                      _MiniIcon(Icons.share_outlined, () => sharePost(post)),
                    ]),
                  ]),
            ),
            const SizedBox(width: 10),
            NetImage(post.thumbUrl, width: 112, height: 84),
          ]),
        ),
      ),
    );
  }
}

class _MiniIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MiniIcon(this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => InkResponse(
        onTap: onTap,
        radius: 20,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Icon(icon, size: 19),
        ),
      );
}

/// Badi card (list ki pehli khabar)
class BigPostCard extends StatelessWidget {
  final Post post;
  const BigPostCard({super.key, required this.post});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPost(context, post),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: NetImage(post.imageUrl ?? post.thumbUrl,
                radius: BorderRadius.zero),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CategoryTag(post.categoryName),
              const SizedBox(height: 6),
              Text(post.title,
                  style: t.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800, height: 1.35)),
              if (post.excerpt.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(post.excerpt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyMedium),
              ],
              const SizedBox(height: 6),
              Text(timeAgo(post.date), style: t.bodySmall),
            ]),
          ),
        ]),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('फिर से कोशिश करें')),
          ]),
        ),
      );
}

/// Loading skeleton
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => Container(
        height: i == 0 ? 240 : 104,
        decoration:
            BoxDecoration(color: c, borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
