# Gamy: rules for Claude (GitHub fixes)

Gamy is a Flutter app (Android + Windows): a blunt study bear that turns students' modules into quizzes and math
problems. Code is in `lib/`, tests in `test/`.

- Keep changes minimal: fix only what the issue is about, no rewrites or extra features.
- Every fix gets a test with the real example that broke (in `test/`, next to the file's other tests).
- Before opening a pull request, run `flutter analyze` (no issues) and `flutter test` (all pass).
- Math problem packs are parts of `lib/algebra.dart`; answers are checked in `lib/solve.dart` (`checkAnswer`).
- Never touch secrets: `desktop_client.json` (gitignored), `SENTRY_DSN`, API keys or tokens.
- No brand names in Gamy's own text. English and Filipino strings live together (`_l('en', 'fil')`, `strings.dart`).
- In the pull request, explain in plain words what was wrong, what changed, and which test proves it.
