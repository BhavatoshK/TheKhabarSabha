import 'dart:async';

import 'package:flutter/material.dart';

import '../config.dart';
import '../models.dart';
import 'common.dart';

/// "मुख्य खबर" – apne aap ghoomne wala slider
class HeroSlider extends StatefulWidget {
  final List<Post> posts;
  const HeroSlider({super.key, required this.posts});
  @override
  State<HeroSlider> createState() => _HeroSliderState();
}

class _HeroSliderState extends State<HeroSlider> {
  final _ctrl = PageController();
  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_ctrl.hasClients || widget.posts.length < 2) return;
      final next = (_i + 1) % widget.posts.length;
      _ctrl.animateToPage(next,
          duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      AspectRatio(
        aspectRatio: 16 / 10,
        child: PageView.builder(
          controller: _ctrl,
          itemCount: widget.posts.length,
          onPageChanged: (i) => setState(() => _i = i),
          itemBuilder: (ctx, i) {
            final p = widget.posts[i];
            return GestureDetector(
              onTap: () => openPost(ctx, p),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(fit: StackFit.expand, children: [
                  NetImage(p.imageUrl, radius: BorderRadius.zero),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                        stops: [0.35, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          color: AppConfig.red,
                          borderRadius: BorderRadius.circular(4)),
                      child: const Text('मुख्य खबर',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (p.categoryName.isNotEmpty)
                            Text(p.categoryName,
                                style: const TextStyle(
                                    color: AppConfig.saffron,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(p.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  height: 1.35,
                                  fontWeight: FontWeight.w800)),
                        ]),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          widget.posts.length,
          (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _i ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == _i ? AppConfig.red : Colors.grey.shade400,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    ]);
  }
}
