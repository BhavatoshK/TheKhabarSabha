import 'package:flutter/material.dart';

import '../widgets/post_list.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  final _debounce = Debouncer();
  String _q = '';

  @override
  void dispose() {
    _debounce.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'खबर खोजें… (जैसे: बिहार, क्रिकेट, भर्ती)',
            border: InputBorder.none,
          ),
          onChanged: (v) => _debounce(() => setState(() => _q = v.trim())),
          onSubmitted: (v) => setState(() => _q = v.trim()),
        ),
        actions: [
          if (_ctrl.text.isNotEmpty)
            IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _ctrl.clear();
                  setState(() => _q = '');
                }),
        ],
      ),
      body: _q.length < 2
          ? const Center(child: Text('कम से कम 2 अक्षर लिखें'))
          : PostList(key: ValueKey(_q), search: _q),
    );
  }
}
