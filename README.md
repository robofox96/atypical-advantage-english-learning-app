# Atypical English

A Flutter implementation of a visual-first written English learning app for the Atypical Advantage hackathon brief.

The app opens directly to Home with a default learner profile. It includes no login/signup, audio, sign language, lip reading, phonics, microphone usage, or timed pressure.

## What Is Included

- Home dashboard with learner profile, points, progress, and selected path.
- Lumio-led pre-assessment matching the supplied purple/lavender/gold visual system.
- Parent profile/dashboard linked to the local learner profile.
- Daily streaks, best streaks, daily lesson goals, and review queue.
- Object Explorer for experiential learning: camera/picture input becomes object, spelling, article use, and a simple sentence.
- Goa-inspired level map with locked, unlocked, completed, and recommended nodes.
- Chapter and lesson navigation.
- Lesson player with concept, meaning map, practice, retry, reveal-answer, and score flow.
- Tappable animated scene cards and trace coaching that responds to learner strokes.
- Animated shadow-hand cues for tapping, arranging tiles, and tracing interactions.
- 4 child-first core courses with 32 playable lessons.
- 1 adult workplace bonus course with 8 playable lessons.
- Five exercise families: drag/drop-style tile building, match, tracing, fill blank, and arrange sentence.
- Local progress persistence through `shared_preferences`.

## Local Setup

Flutter and Dart are required. They were not installed in this environment when the project was created.

```bash
flutter pub get
flutter run
flutter test
```

## Vision Endpoint

There is no official public Google Lens mobile API wired directly into the app.
For production, use the Lens-like gateway pattern so credentials stay outside
the client. Run with a Google Cloud Vision or ML Kit-backed endpoint:

```bash
flutter run --dart-define=VISION_ENDPOINT=https://your-backend.example/vision-label
```

The endpoint receives:

```json
{ "imageBase64": "..." }
```

It can return a simple payload:

```json
{ "word": "cup", "confidence": 0.93 }
```

or a Cloud Vision-style response with `localizedObjectAnnotations` or
`labelAnnotations`.

For a restricted hackathon demo key, the app can also call Google Cloud Vision
directly:

```bash
flutter run --dart-define=GOOGLE_CLOUD_VISION_API_KEY=your_restricted_key
```

Without either define, Object Explorer stays in demo mode for walkthroughs.

If platform directories are missing after a manual checkout, run:

```bash
flutter create --project-name atypical_english --platforms=android,ios,web .
```

Then rerun `flutter pub get`.
