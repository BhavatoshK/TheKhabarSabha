import 'package:flutter/material.dart';

import '../config.dart';
import '../widgets/common.dart';
import '../widgets/post_list.dart';
import 'category_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tabs = Sections.homeTabs;
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 12,
          title: const Wordmark(),
          actions: [
            IconButton(
              tooltip: 'खोजें',
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SearchScreen())),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [for (final s in tabs) Tab(text: s.title)],
          ),
        ),
        body: TabBarView(children: [
          for (final s in tabs)
            s == Sections.jobs
                ? const _JobsTab()
                : PostList(
                    categories: s.categoryIds,
                    withHero: s == Sections.latest,
                  ),
        ]),
      ),
    );
  }
}

/// नौकरी tab: upar sub-section chips, neeche saari job updates
class _JobsTab extends StatelessWidget {
  const _JobsTab();
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          children: [
            for (final s in Sections.jobsSub)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  avatar: Icon(s.icon, size: 18, color: AppConfig.red),
                  label: Text(s.title),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => CategoryScreen(section: s))),
                ),
              ),
          ],
        ),
      ),
      Expanded(child: PostList(categories: Sections.jobs.categoryIds)),
    ]);
  }
}
