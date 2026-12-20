# OrbitalPulse

Polished Flutter Android app that organizes latest technology happenings with focus on:

1. **Elon Musk projects** — SpaceX, Tesla, xAI, Neuralink, Boring Company, Starlink
2. **AI** — news and updates from AI labs and tech publishers (new in 0.4.0)
3. **Robotics** around the world
4. **Space technology** news
5. **Rocket launches** — scheduled windows, payload info, live-stream links
6. **Videos** — newest real YouTube videos (Elon / AI / Robotics / Space filter chips)

## Navigation (0.4.0)

Material 3 dark theme, modern tech aesthetic. The bottom navigation has three destinations:

- **News** — a top switcher with four topics: **Elon · AI · Robotics · Space**. Tap a topic or
  swipe left/right to move between them. Each topic keeps its loaded stories and scroll
  position while you switch. The app bar shows the current topic (e.g. "News · AI").
- **Launches**
- **Videos** — filter chips **Elon · AI · Robotics · Space**.

To see AI news: open **News** and tap **AI** (second topic). To see AI videos: open **Videos**
and tap the **AI** chip.

### AI news sources

Direct publisher RSS/Atom feeds, verified live (Dec 2026): TechCrunch AI, The Verge AI,
Ars Technica AI, MIT Technology Review AI, The Decoder, WIRED AI, OpenAI News,
Google DeepMind blog, Google AI blog (non-AI posts filtered out by title), and the
Hugging Face blog. Feeds are merged, de-duplicated by link and title, and sorted newest
first. Topic tags: OpenAI, Anthropic, Google, xAI, Meta, NVIDIA, Open Source, Agents, Models.

### AI video channels

Public YouTube channel RSS feeds, verified live (Dec 2026): Two Minute Papers, AI Explained,
Matt Wolfe, Matthew Berman, Wes Roth, TheAIGRID, bycloud, Sam Witteveen, OpenAI,
Google DeepMind, Anthropic, plus NVIDIA and Fireship (AI-related titles only).

All content is live: news from public RSS/Atom feeds (`lib/services/feed_sources.dart`),
launches from Launch Library 2, and videos from public YouTube channel RSS feeds
(`https://www.youtube.com/feeds/videos.xml?channel_id=…`, no API key; channel list in
`lib/services/video_sources.dart`). Last good results are cached for offline use.

Check every source from the command line:

```bash
dart run tool/verify_feeds.dart --launches --videos   # or --videos-only
```

## Download APK (Android)

Install the latest debug build without building from source:

**Permanent latest download link:**

https://github.com/sicpoe-wq/orbital-pulse/releases/latest/download/OrbitalPulse-debug.apk

- Package ID: `com.tim.orbital_pulse`
- Build type: debug (for demo / sideload)
- On Android: enable **Install unknown apps** for your browser/file manager, then open the APK

New releases keep the same asset name (`OrbitalPulse-debug.apk`), so that link stays valid when updates are published.

Browse all versions: https://github.com/sicpoe-wq/orbital-pulse/releases

## Requirements (build from source)

- Flutter SDK 3.35+ (Dart 3.9+)
- Android SDK (API 35 recommended) + JDK 17
- Connected device or emulator for `flutter run`

## Project layout

```
lib/
  main.dart
  theme/app_theme.dart
  models/          news_item.dart, launch_item.dart, video_item.dart
  services/        feed_*, news_service, launch_service, video_* , cache_store
  widgets/         news_card.dart, launch_card.dart, video_card.dart, ...
  screens/         home_shell.dart, news_section.dart, news_feed_screen.dart, launches_screen.dart, videos_screen.dart
```

## Setup

```bash
git clone https://github.com/sicpoe-wq/orbital-pulse.git
cd orbital-pulse
flutter pub get
```

## Run on a device / emulator

```bash
flutter run
```

## Build debug APK

```bash
flutter build apk --debug
```

Output:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Release (needs signing config):

```bash
flutter build apk --release
```

## Analyze

```bash
flutter analyze
```

## Dependencies

| Package | Use |
|---------|-----|
| `http` | Ready for live API calls |
| `url_launcher` | Open article / YouTube stream URLs |
| `cached_network_image` | Image caching when remote thumbs are added |
| `intl` | Date / window formatting |
| `google_fonts` | Inter + Orbitron typography |

## Notes

- Package ID: `com.tim.orbital_pulse`
