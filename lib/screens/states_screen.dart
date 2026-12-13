import 'package:flutter/material.dart';

import '../config.dart';
import 'category_screen.dart';

/// राज्य – saare rajyon ki list
class StatesScreen extends StatelessWidget {
  const StatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
          title: const Text('राज्य',
              style: TextStyle(fontWeight: FontWeight.w800))),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.6,
        ),
        itemCount: Sections.states.length,
        itemBuilder: (ctx, i) {
          final s = Sections.states[i];
          return Material(
            color: dark ? const Color(0xFF111827) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.push(ctx,
                  MaterialPageRoute(builder: (_) => CategoryScreen(section: s))),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: const BoxDecoration(
                  border: Border(
                      left: BorderSide(color: AppConfig.saffron, width: 4)),
                ),
                child: Row(children: [
                  const Icon(Icons.location_on, color: AppConfig.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(s.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}
