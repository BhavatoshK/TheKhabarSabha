import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../services/api.dart';
import '../services/settings.dart';
import '../widgets/common.dart';

/// Website ka page (हमारे बारे में, प्राइवेसी पॉलिसी, संपर्क) – app ke andar
class PageScreen extends StatefulWidget {
  final String slug;
  final String title;
  const PageScreen({super.key, required this.slug, required this.title});
  @override
  State<PageScreen> createState() => _PageScreenState();
}

class _PageScreenState extends State<PageScreen> {
  late Future<Post?> _f = Api.instance.page(widget.slug);

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final body = 16.5 * s.fontScale;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.title,
              style: const TextStyle(fontWeight: FontWeight.w800))),
      body: FutureBuilder<Post?>(
        future: _f,
        builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final p = snap.data;
          if (snap.hasError || p == null) {
            return ErrorView(
              message: 'पेज लोड नहीं हो सका',
              onRetry: () =>
                  setState(() => _f = Api.instance.page(widget.slug)),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            children: [
              Text(p.title,
                  style: TextStyle(
                      fontSize: 22 * s.fontScale,
                      fontWeight: FontWeight.w800,
                      height: 1.35)),
              const SizedBox(height: 14),
              HtmlWidget(
                p.content,
                textStyle: TextStyle(fontSize: body, height: 1.7),
                onTapUrl: (url) async {
                  await launchUrl(Uri.parse(url),
                      mode: LaunchMode.externalApplication);
                  return true;
                },
                customStylesBuilder: (el) {
                  switch (el.localName) {
                    case 'p':
                      return {'margin': '0 0 12px 0'};
                    case 'a':
                      return {'color': dark ? '#8FB0FF' : '#0B1F4B'};
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Center(child: Wordmark(size: 18)),
            ],
          );
        },
      ),
    );
  }
}
