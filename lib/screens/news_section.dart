import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/news_item.dart';
import '../theme/app_theme.dart';
import 'news_feed_screen.dart';

/// The News bottom-nav destination: one top tab per news topic
/// (Elon · AI · Robotics · Space). Tap a tab or swipe to switch.
class NewsSection extends StatefulWidget {
  const NewsSection({super.key, this.onTopicChanged});

  /// Called with the visible topic whenever it changes (for the app bar label).
  final ValueChanged<NewsCategory>? onTopicChanged;

  static const _screens = {
    NewsCategory.elon: NewsFeedScreen(
      category: NewsCategory.elon,
      title: 'Elon projects',
      subtitle: 'SpaceX · Tesla · xAI · Neuralink · Boring Company',
    ),
    NewsCategory.ai: NewsFeedScreen(
      category: NewsCategory.ai,
      title: 'Artificial intelligence',
      subtitle: 'Models, labs, agents, and AI industry news',
    ),
    NewsCategory.robotics: NewsFeedScreen(
      category: NewsCategory.robotics,
      title: 'Robotics worldwide',
      subtitle: 'Humanoids, warehouse bots, and autonomy advances',
    ),
    NewsCategory.space: NewsFeedScreen(
      category: NewsCategory.space,
      title: 'Space technology',
      subtitle: 'Agencies, observatories, and orbital industry',
    ),
  };

  @override
  State<NewsSection> createState() => _NewsSectionState();
}

class _NewsSectionState extends State<NewsSection>
    with SingleTickerProviderStateMixin {
  static const _topics = NewsCategory.newsTopics;
  late final TabController _controller = TabController(
    length: _topics.length,
    vsync: this,
  )..addListener(_onTab);
  int _last = 0;

  void _onTab() {
    if (_controller.index == _last) return;
    _last = _controller.index;
    widget.onTopicChanged?.call(_topics[_last]);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _topics[_controller.index];
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppTheme.surfaceHigh,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: TabBar(
            controller: _controller,
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.accent.withValues(alpha: 0.55),
              ),
            ),
            splashBorderRadius: BorderRadius.circular(10),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            labelStyle: GoogleFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
            unselectedLabelStyle: GoogleFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
            labelPadding: EdgeInsets.zero,
            tabs: [
              for (final t in _topics)
                Tab(
                  height: 38,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (t == NewsCategory.ai) ...[
                        Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: selected == t
                              ? AppTheme.accentAlt
                              : Colors.white54,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Flexible(
                        child: Text(
                          t.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _controller,
            children: [for (final t in _topics) NewsSection._screens[t]!],
          ),
        ),
      ],
    );
  }
}
