import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../services/api.dart';
import '../services/notify.dart';
import 'article_screen.dart';
import 'bookmarks_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'states_screen.dart';
import 'videos_screen.dart';

final shellKey = GlobalKey<ShellState>();

/// Neeche ka navigation bar: होम | राज्य | वीडियो | सेव्ड | सेटिंग
/// Har tab ka apna Navigator hai, isliye khabar kholne par bhi
/// neeche ka menu dikhta rehta hai.
class Shell extends StatefulWidget {
  Shell() : super(key: shellKey);
  @override
  State<Shell> createState() => ShellState();
}

class ShellState extends State<Shell> {
  int _i = 0;
  final _navKeys = List.generate(5, (_) => GlobalKey<NavigatorState>());
  static const _roots = <Widget>[
    HomeScreen(),
    StatesScreen(),
    VideosScreen(),
    BookmarksScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    NotifyService.tappedPostId.addListener(_onNotifTap);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onNotifTap());
  }

  @override
  void dispose() {
    NotifyService.tappedPostId.removeListener(_onNotifTap);
    super.dispose();
  }

  Future<void> _onNotifTap() async {
    final id = NotifyService.tappedPostId.value;
    if (id == null) return;
    NotifyService.tappedPostId.value = null;
    try {
      final p = await Api.instance.post(id);
      openArticle(p);
    } catch (_) {}
  }

  /// Kisi bhi jagah se khabar kholna (current tab ke andar)
  void openArticle(Post p) {
    _navKeys[_i].currentState?.push(
        MaterialPageRoute(builder: (_) => ArticleScreen(post: p)));
  }

  void _select(int i) {
    if (i == _i) {
      // usi tab par dobara tap -> us tab ki pehli screen
      _navKeys[i].currentState?.popUntil((r) => r.isFirst);
    } else {
      setState(() => _i = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = _navKeys[_i].currentState;
        if (nav != null && nav.canPop()) {
          nav.pop();
        } else if (_i != 0) {
          setState(() => _i = 0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _i,
          children: [
            for (var t = 0; t < _roots.length; t++)
              Navigator(
                key: _navKeys[t],
                onGenerateRoute: (_) =>
                    MaterialPageRoute(builder: (_) => _roots[t]),
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          height: 64,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'होम'),
            NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map),
                label: 'राज्य'),
            NavigationDestination(
                icon: Icon(Icons.smart_display_outlined),
                selectedIcon: Icon(Icons.smart_display),
                label: 'वीडियो'),
            NavigationDestination(
                icon: Icon(Icons.bookmark_border),
                selectedIcon: Icon(Icons.bookmark),
                label: 'सेव्ड'),
            NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'सेटिंग'),
          ],
        ),
      ),
    );
  }
}
