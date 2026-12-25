import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../services/api.dart';
import '../widgets/common.dart';
import '../widgets/post_list.dart';
import 'category_screen.dart';
import 'page_screen.dart';
import 'search_screen.dart';

/// Home: tabs website ki categories (pillars) se bante hain.
/// Site par naya pillar banate hi yahan apne aap tab aa jaata hai.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<HomeSection>? _tabs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final t = await Api.instance.homeSections();
      if (mounted && t.length > 1) setState(() => _tabs = t);
    } catch (_) {}
    if (_tabs == null && mounted) {
      // offline aur pehli baar: purani fixed list
      setState(() => _tabs = [
            for (final s in Sections.homeTabs)
              HomeSection(s.title, s.slugs.isEmpty ? '' : s.slugs.first, const [])
          ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;
    final appBar = AppBar(
      titleSpacing: 12,
      title: const Wordmark(),
      actions: [
        IconButton(
          tooltip: 'खोजें',
          icon: const Icon(Icons.search),
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const SearchScreen())),
        ),
      ],
    );
    if (tabs == null) {
      return Scaffold(appBar: appBar, body: const ListSkeleton());
    }
    return DefaultTabController(
      key: ValueKey(tabs.map((t) => t.slug).join('|')),
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: appBar.titleSpacing,
          title: appBar.title,
          actions: appBar.actions,
          bottom: TabBar(
            isScrollable: true,
            tabs: [for (final s in tabs) Tab(text: s.title)],
          ),
        ),
        body: TabBarView(children: [
          for (final s in tabs)
            s.isLatest
                ? const PostList(withHero: true)
                : _PillarTab(section: s),
        ]),
      ),
    );
  }
}

/// Ek pillar ka tab: upar sub-category chips (agar hon), neeche saari khabrein
class _PillarTab extends StatelessWidget {
  final HomeSection section;
  const _PillarTab({required this.section});

  bool get _isBazaar => section.slug == 'bazaar-sabha';

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (_isBazaar) ...[
        _chip(context, Icons.calculate_outlined, 'कैलकुलेटर', () {
          launchUrl(Uri.parse('${AppConfig.siteUrl}/bazaar-calculator/'),
              mode: LaunchMode.inAppBrowserView);
        }),
        _chip(context, Icons.menu_book_outlined, 'शब्दकोश', () {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const PageScreen(
                  slug: 'bazaar-shabdkosh', title: 'बाजार शब्दकोश')));
        }),
      ],
      for (final c in section.children)
        _chip(context, c.icon, c.title, () {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => CategoryScreen(section: c)));
        }),
    ];
    final list = PostList(slugs: [section.slug]);
    return Column(children: [
      if (chips.isNotEmpty)
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            children: chips,
          ),
        ),
      if (_isBazaar)
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
          child: Text(
            'बाजार सभा के लेख केवल जानकारी के लिए हैं, निवेश की सलाह नहीं। निवेश से पहले SEBI-पंजीकृत सलाहकार से राय लें।',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      Expanded(child: list),
    ]);
  }

  Widget _chip(BuildContext context, IconData icon, String label,
          VoidCallback onTap) =>
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ActionChip(
          avatar: Icon(icon, size: 18, color: AppConfig.red),
          label: Text(label),
          onPressed: onTap,
        ),
      );
}
