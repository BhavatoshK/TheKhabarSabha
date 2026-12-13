import 'package:flutter/material.dart';

import '../config.dart';
import '../widgets/post_list.dart';

class CategoryScreen extends StatelessWidget {
  final Section section;
  const CategoryScreen({super.key, required this.section});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(section.title,
              style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: PostList(categories: section.categoryIds),
      );
}
