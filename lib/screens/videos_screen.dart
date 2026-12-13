import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../models.dart';
import '../services/api.dart';
import '../widgets/common.dart';

/// YouTube @thekhabarsabha ke naye videos
class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});
  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  late Future<List<Video>> _f = Api.instance.videos();

  void _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('वीडियो', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton.icon(
            onPressed: () => _open(
                'https://www.youtube.com/${AppConfig.youtubeHandle}?sub_confirmation=1'),
            icon: const Icon(Icons.notifications_active_outlined,
                color: AppConfig.red),
            label: const Text('सब्सक्राइब',
                style: TextStyle(color: AppConfig.red, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: FutureBuilder<List<Video>>(
        future: _f,
        builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const ListSkeleton();
          }
          if (snap.hasError || (snap.data?.isEmpty ?? true)) {
            return ErrorView(
              message: snap.hasError
                  ? 'वीडियो लोड नहीं हो सके'
                  : 'अभी कोई वीडियो नहीं',
              onRetry: () => setState(() => _f = Api.instance.videos()),
            );
          }
          final v = snap.data!;
          return RefreshIndicator(
            onRefresh: () async {
              setState(() => _f = Api.instance.videos());
              await _f;
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: v.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) => Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _open(v[i].url),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Stack(fit: StackFit.expand, children: [
                            NetImage(v[i].thumb, radius: BorderRadius.zero),
                            const Center(
                              child: CircleAvatar(
                                radius: 28,
                                backgroundColor: AppConfig.red,
                                child: Icon(Icons.play_arrow,
                                    color: Colors.white, size: 36),
                              ),
                            ),
                          ]),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(v[i].title,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(timeAgo(v[i].published), style: t.bodySmall),
                              ]),
                        ),
                      ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
