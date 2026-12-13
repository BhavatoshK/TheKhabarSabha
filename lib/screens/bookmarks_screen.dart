import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/settings.dart';
import '../widgets/common.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BookmarksModel>();
    return Scaffold(
      appBar: AppBar(
          title: const Text('सेव्ड खबरें',
              style: TextStyle(fontWeight: FontWeight.w800))),
      body: b.items.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.bookmark_add_outlined, size: 56, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('किसी भी खबर पर 🔖 दबाएं – वह यहां सेव होगी और\nबिना इंटरनेट के भी पढ़ी जा सकेगी।',
                      textAlign: TextAlign.center),
                ]),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: b.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final p = b.items[i];
                return Dismissible(
                  key: ValueKey(p.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                        color: Colors.red.shade400,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => b.remove(p.id),
                  child: PostCard(post: p),
                );
              },
            ),
    );
  }
}
