import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../services/notify.dart';
import '../services/settings.dart';
import '../widgets/common.dart';
import 'page_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  void _page(BuildContext context, String slug, String title) =>
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PageScreen(slug: slug, title: title)));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    final t = Theme.of(context).textTheme;

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(text,
              style: t.labelLarge?.copyWith(
                  color: AppConfig.red, fontWeight: FontWeight.w800)),
        );

    return Scaffold(
      appBar: AppBar(
          title: const Text('सेटिंग',
              style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(children: [
        header('दिखावट'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('लाइट')),
              ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('डार्क')),
              ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.phone_android),
                  label: Text('फ़ोन जैसा')),
            ],
            selected: {s.themeMode},
            onSelectionChanged: (v) => s.setTheme(v.first),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.text_fields),
          title: const Text('अक्षर का आकार'),
          subtitle: Slider(
            value: s.fontScale,
            min: 0.8,
            max: 1.6,
            divisions: 8,
            label: '${(s.fontScale * 100).round()}%',
            onChanged: s.setFont,
          ),
          trailing: Text('${(s.fontScale * 100).round()}%'),
        ),
        header('खबर सुनें'),
        ListTile(
          leading: const Icon(Icons.speed),
          title: const Text('बोलने की रफ़्तार'),
          subtitle: Slider(
            value: s.ttsRate,
            min: 0.3,
            max: 0.8,
            divisions: 5,
            label: s.ttsRate <= 0.4
                ? 'धीमी'
                : (s.ttsRate >= 0.65 ? 'तेज़' : 'सामान्य'),
            onChanged: s.setTtsRate,
          ),
        ),
        header('सूचनाएं'),
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_outlined),
          title: const Text('ब्रेकिंग न्यूज़ नोटिफिकेशन'),
          subtitle: const Text(
              'राष्ट्रीय व विशेष पड़ताल की नई बड़ी खबर पर सूचना (रात 11 से सुबह 6 बजे तक बंद)'),
          value: s.notifications,
          onChanged: (v) async {
            final ok = await NotifyService.setEnabled(v);
            s.setNotifications(v && ok);
            if (v && !ok && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      'नोटिफिकेशन की अनुमति नहीं मिली। फ़ोन की Settings > Apps > The Khabar Sabha में Notifications चालू करें।')));
            }
          },
        ),
        header('हमसे जुड़ें'),
        ListTile(
          leading: const Icon(Icons.smart_display_outlined, color: AppConfig.red),
          title: const Text('YouTube चैनल'),
          subtitle: const Text(AppConfig.youtubeHandle),
          onTap: () => _open('https://www.youtube.com/${AppConfig.youtubeHandle}'),
        ),
        ListTile(
          leading: const Icon(Icons.share_outlined),
          title: const Text('ऐप शेयर करें'),
          onTap: () => Share.share(
              'The Khabar Sabha – खबरों से आगे, बदलाव की दिशा में।\nऐप डाउनलोड करें: ${AppConfig.playStoreUrl}'),
        ),
        ListTile(
          leading: const Icon(Icons.star_outline),
          title: const Text('ऐप को रेटिंग दें'),
          onTap: () => _open(AppConfig.playStoreUrl),
        ),
        ListTile(
          leading: const Icon(Icons.mail_outline),
          title: const Text('खबर या सुझाव भेजें'),
          subtitle: const Text(AppConfig.contactEmail),
          onTap: () => _open(
              'mailto:${AppConfig.contactEmail}?subject=${Uri.encodeComponent('TKS App - सुझाव')}'),
        ),
        header('जानकारी'),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('हमारे बारे में'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _page(context, AppConfig.aboutSlug, 'हमारे बारे में'),
        ),
        ListTile(
          leading: const Icon(Icons.call_outlined),
          title: const Text('संपर्क करें'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _page(context, AppConfig.contactSlug, 'संपर्क करें'),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('प्राइवेसी पॉलिसी'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              _page(context, AppConfig.privacySlug, 'प्राइवेसी पॉलिसी'),
        ),
        const SizedBox(height: 24),
        const Center(child: Wordmark(size: 20)),
        const SizedBox(height: 6),
        Center(child: Text(AppConfig.tagline, style: t.bodySmall)),
        const SizedBox(height: 4),
        Center(
            child: Text(AppConfig.slogan,
                style: t.bodySmall?.copyWith(fontStyle: FontStyle.italic))),
        const SizedBox(height: 32),
      ]),
    );
  }
}
