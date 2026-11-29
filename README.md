# Gamy 🐻

A blunt, roasting talking-bear study buddy. Students upload their school modules, and Gamy turns them into quizzes,
makes math problems for the lessons they cover, and chats with them about the lesson.

Built with **Flutter** (Dart) for **Windows** and **Android**.

## Features
- **Quizzes from your own modules:** multiple choice, true or false, fill in the blank, identification, matching,
  mixed, and problem solving (1–100 questions). Review shows right and wrong answers with explanations and full
  worked solutions.
- **Problem solving for any major:** Gamy reads which lessons a module teaches and makes new problems for them at
  Easy / Medium / Hard, with hints and every step. About 120 lessons: algebra, trigonometry, statistics, calculus,
  linear algebra, numerical methods, discrete math, chemistry, physics, biology, health sciences, aviation, civil
  engineering, architecture, engineering economy, business math, accounting, economics and circuits. The module's
  own worked examples come first, with new numbers. Problems a student already got aren't repeated.
- **Chat** with Gamy about the modules. He's blunt and roasts wrong answers, never the person.
- **Gamy's own AI, on the device:** no API keys and no paid AI service. A small language model and a meaning-based
  search run on the student's computer or phone (optional downloads). Wikipedia fills in explanations when online.
- **Modules:** PDF, Word (.docx), text, and photos (Android). Organized into subjects the student creates.
- English and Filipino, night mode, Report a problem (in Settings).

## Privacy
- Lessons, scores and chats are saved **on the device**. Signing in with Google is optional and only backs up the
  student's lessons (Firebase), so they come back on a new device.
- Personal details (emails, phone numbers, school names) are filtered out of chat and quizzes.
- Crash reports go to Sentry with no personal data. See `lib/terms.dart` and `site/privacy.html`.

## Project layout
| File | What it does |
|---|---|
| `lib/main.dart` | App start, tabs, themes, crash reports |
| `lib/store.dart` | SQLite on the device, free-plan limits, smart-search index, problems already seen |
| `lib/rules.dart` | Quiz maker (no AI), privacy filter, PDF text cleanup |
| `lib/solve.dart` | Formula problems, numerical methods (bisection, Jacobi…), answer checking |
| `lib/examples.dart` | The module's own worked examples with new numbers |
| `lib/algebra.dart` | Problem packs: which lessons a module teaches, and the pack files (`college.dart`, `calculus.dart`, `chem.dart`, `econ.dart`, `electric.dart`…) |
| `lib/brain.dart` | Gamy's on-device AI and smart search |
| `lib/wiki.dart` | Wikipedia lookups |
| `lib/account.dart` | Optional Google sign-in and lesson backup |
| `lib/chat.dart`, `lib/quiz.dart`, `lib/upload.dart`, `lib/settings.dart`, `lib/setup.dart` | The screens |
| `lib/contact.dart` | Report a problem |
| `lib/paywall.dart` | Gamy Pro |
| `lib/gamy.dart` | Gamy's animation and speech bubble |
| `lib/strings.dart` | English and Filipino text |
| `lib/terms.dart` | Terms of Use and Privacy Policy |
| `assets/gamy/` | Gamy's drawings (original art) |

## Run, check and build
```
flutter pub get
flutter run -d windows                 # on PC
flutter run --release -d <phone id>    # on an Android phone (see: flutter devices)
.\check.ps1                            # every check: analyze, all tests, Firebase rules tests
flutter test tool/preview_test.dart    # writes sample problems for every lesson to build/preview.txt
flutter build apk --release --split-per-abi
```
`desktop_client.json` (Google sign-in on Windows, Sentry key) is kept out of Git; never commit it.

## Monitoring
New Sentry crashes become GitHub issues every 6 hours, and Claude comments the likely cause
(`.github/workflows/crashes.yml`). Writing `@claude` on an issue asks Claude for a fix pull request
(`claude.yml`); the checks run on it before merging.

## Status
Getting ready for launch: Microsoft Store first, Android closed test alongside. Free-plan limits are off for testing
(`pro = true` in `lib/store.dart`).

© 2026 BuddyBear. All rights reserved. Gamy's character and artwork are original and not licensed for reuse.
