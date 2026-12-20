import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_pulse/main.dart';
import 'package:orbital_pulse/models/news_item.dart';
import 'package:orbital_pulse/screens/news_section.dart';
import 'package:orbital_pulse/services/feed_parser.dart';
import 'package:orbital_pulse/services/feed_sources.dart';
import 'package:orbital_pulse/services/news_service.dart';
import 'package:orbital_pulse/services/video_parser.dart';
import 'package:orbital_pulse/services/video_sources.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _rssItem(String title, String link, String date, {String desc = ''}) =>
    '<item><title>$title</title><link>$link</link>'
    '<pubDate>$date</pubDate><description>$desc</description></item>';

void main() {
  group('AI news sources', () {
    test('AI category is configured with direct publisher feeds', () {
      final feeds = FeedSources.byCategory[NewsCategory.ai];
      expect(feeds, isNotNull);
      expect(feeds!.length, greaterThanOrEqualTo(6));
      for (final f in feeds) {
        expect(f.url, startsWith('https://'), reason: f.name);
        expect(f.isGoogleNews, isFalse, reason: '${f.name} should be a direct feed');
      }
      final names = feeds.map((f) => f.name).toSet();
      expect(names, containsAll(['TechCrunch', 'The Verge', 'OpenAI']));
    });

    test('news topics order is Elon, AI, Robotics, Space', () {
      expect(NewsCategory.newsTopics.map((c) => c.label),
          ['Elon', 'AI', 'Robotics', 'Space']);
    });
  });

  group('AI tagging', () {
    test('tags companies and themes', () {
      expect(FeedParser.autoTags(NewsCategory.ai, 'OpenAI launches new ChatGPT agent'),
          containsAll(['OpenAI', 'Agents']));
      expect(FeedParser.autoTags(NewsCategory.ai, 'Anthropic releases Claude update'),
          contains('Anthropic'));
      expect(FeedParser.autoTags(NewsCategory.ai, 'Google DeepMind unveils Gemini'),
          contains('Google'));
      expect(FeedParser.autoTags(NewsCategory.ai, 'xAI Grok update'), contains('xAI'));
      expect(FeedParser.autoTags(NewsCategory.ai, "Meta's Llama goes open-weight"),
          containsAll(['Meta', 'Open Source']));
      expect(FeedParser.autoTags(NewsCategory.ai, 'NVIDIA ships new GPUs'),
          contains('NVIDIA'));
    });

    test('does not match partial words or other categories', () {
      expect(FeedParser.autoTags(NewsCategory.ai, 'Metallic paint and llamas'),
          isNot(contains('Meta')));
      expect(FeedParser.autoTags(NewsCategory.robotics, 'OpenAI robot'), isEmpty);
      expect(FeedParser.autoTags(NewsCategory.elon, 'SpaceX Starship'),
          contains('SpaceX'));
    });

    test('AI RSS items get AI tags and keep article links', () {
      final xml = '<?xml version="1.0"?><rss version="2.0"><channel>'
          '${_rssItem('Anthropic and OpenAI race on agents', 'https://example.org/ai/agents-race/', 'Sun, 20 Dec 2026 10:00:00 +0000')}'
          '</channel></rss>';
      const src = FeedSource(name: 'Example', url: 'x');
      final it = FeedParser.parse(xml, src, NewsCategory.ai).single;
      expect(it.category, NewsCategory.ai);
      expect(it.articleUrl, 'https://example.org/ai/agents-race/');
      expect(it.tags, containsAll(['Anthropic', 'OpenAI', 'Agents']));
      expect(it.tags.length, lessThanOrEqualTo(3));
    });

    test('feed keyword filter drops unrelated posts', () {
      final xml = '<?xml version="1.0"?><rss version="2.0"><channel>'
          '${_rssItem('Try the new Google Finance app on iOS', 'https://blog.google/finance/', 'Sun, 20 Dec 2026 10:00:00 +0000')}'
          '${_rssItem('Gemini 4 is helping scientists', 'https://blog.google/gemini-4/', 'Sun, 20 Dec 2026 09:00:00 +0000')}'
          '</channel></rss>';
      final src = FeedSource(
          name: 'Google', url: 'x', keywords: RegExp(r'\bgemini\b', caseSensitive: false));
      final items = FeedParser.parse(xml, src, NewsCategory.ai);
      expect(items.map((i) => i.title), ['Gemini 4 is helping scientists']);
    });
  });

  test('merge dedupes AI items by link and normalized title, newest first', () {
    NewsItem n(String title, String url, String t) => NewsItem(
        id: url, title: title, source: 's', summary: '',
        publishedAt: DateTime.parse(t), category: NewsCategory.ai, articleUrl: url);
    final out = NewsService.mergeAndDedupe([
      n('Old story', 'https://a.example/old', '2026-12-10T00:00:00Z'),
      n('OpenAI launches model!', 'https://a.example/x', '2026-12-19T01:00:00Z'),
      n('OpenAI launches model', 'https://b.example/y', '2026-12-19T00:00:00Z'),
      n('Syndicated copy', 'https://a.example/x/', '2026-12-18T00:00:00Z'),
    ]);
    expect(out.map((i) => i.title), ['OpenAI launches model!', 'Old story']);
  });

  group('AI videos', () {
    test('AI video category has verified-looking channel ids', () {
      final chans = VideoSources.byCategory[NewsCategory.ai];
      expect(chans, isNotNull);
      expect(chans!.length, greaterThanOrEqualTo(8));
      for (final c in chans) {
        expect(c.channelId, matches(RegExp(r'^UC[A-Za-z0-9_-]{22}$')), reason: c.name);
      }
      expect(chans.map((c) => c.name), containsAll(['Two Minute Papers', 'AI Explained', 'OpenAI']));
    });

    test('AI videos get AI tags and keyword filter applies', () {
      String entry(String id, String title) => '<entry><yt:videoId>$id</yt:videoId>'
          '<title>$title</title>'
          '<link rel="alternate" href="https://www.youtube.com/watch?v=$id"/>'
          '<published>2026-12-19T00:00:00+00:00</published></entry>';
      final xml = '<?xml version="1.0"?><feed xmlns:yt="http://www.youtube.com/xml/schemas/2015" '
          'xmlns="http://www.w3.org/2005/Atom">'
          '${entry('AAAAAAAAAAA', 'PHP defender rebuilt in Rust')}'
          '${entry('BBBBBBBBBBB', 'OpenAI just crashed Anthropic party')}'
          '</feed>';
      final ch = VideoChannel(name: 'Fireship', channelId: 'UCsBjURrPoezykLs9EqgamOA', keywords: aiTopicKw);
      final items = VideoParser.parse(xml, ch, NewsCategory.ai);
      expect(items, hasLength(1));
      expect(items.single.url, 'https://www.youtube.com/watch?v=BBBBBBBBBBB');
      expect(items.single.category, NewsCategory.ai);
      expect(items.single.tags, containsAll(['OpenAI', 'Anthropic']));
    });
  });

  testWidgets('News tab has Elon/AI/Robotics/Space switcher; tap AI', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const OrbitalPulseApp());
    await tester.pump();
    expect(find.text('News'), findsOneWidget);
    expect(find.text('Launches'), findsOneWidget);
    expect(find.text('Videos'), findsOneWidget);
    expect(find.byType(NewsSection), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(4));
    for (final label in ['Elon', 'Robotics', 'Space']) {
      expect(find.widgetWithText(Tab, label), findsOneWidget);
    }
    await tester.tap(find.widgetWithText(Tab, 'AI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Artificial intelligence'), findsOneWidget);
    expect(find.text('News · AI'), findsOneWidget);

    await tester.tap(find.text('Videos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.widgetWithText(ChoiceChip, 'AI'), findsOneWidget);
  });
}
