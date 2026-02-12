# Repository Guidelines

## Project Structure & Module Organization
- App code lives in `lib/`:
  - Entry: `lib/main.dart`; data: `lib/database.dart`, models in `lib/models/`.
  - UI: pages in `lib/pages/` and shared widgets in `lib/utils/`.
  - Local plugin: `lib/plugins/flutter_compass/` (path dependency).
- Tests in `test/` (e.g., `test/widget_test.dart`).
- Assets in `assets/images/` (declared in `pubspec.yaml`).
- Platform folders: `android/`, `ios/`, `macos/`, `windows/`, `linux/`, `web/`.
- Do not edit generated code or build outputs in `build/` or `*/generated_*` files.

## Build, Test, and Development Commands
- Install deps: `flutter pub get`
- Run app: `flutter run` (e.g., `flutter run -d chrome` for web)
- Analyze code: `flutter analyze`
- Format code: `dart format .` (CI-friendly) or `flutter format .`
- Run tests: `flutter test`
- Build releases: `flutter build apk --release`, `flutter build ios --release`, `flutter build web`

## Coding Style & Naming Conventions
- Follow Dart/Flutter style; `analysis_options.yaml` includes `flutter_lints`.
- Indentation: 2 spaces; include trailing commas to improve widget formatting.
- Filenames: `snake_case.dart` (e.g., `home_page.dart`).
- Types/classes: `UpperCamelCase`; methods/vars: `lowerCamelCase`.
- Widgets: prefer `StatelessWidget` when possible; keep widgets small and reusable in `lib/utils/`.

## Testing Guidelines
- Place tests under `test/` and name files `*_test.dart`.
- Use `flutter_test` for unit and widget tests; group by feature/page.
- Aim to cover navigation, date/time logic, and persistence (`hive_ce`).
- Run locally with `flutter test`; add golden tests for UI where stable.

## Commit & Pull Request Guidelines
- Use Conventional Commits: `feat:`, `fix:`, `chore:`, `docs:`, `refactor:`, `test:`.
- Keep commits focused and descriptive (imperative mood).
- PRs must include: summary, screenshots for UI changes, steps to test, and linked issues.
- Ensure `flutter analyze`, `dart format .`, and `flutter test` pass before requesting review.

## Security & Configuration Tips
- Do not commit secrets or API keys. Use platform secure storage when needed.
- Update platform permissions for sensors/location: Android (`AndroidManifest.xml`), iOS (`Info.plist`).
- When touching `flutter_compass` path plugin, test on Android and iOS for permission flows.

## Agent-Specific Notes
- Respect this structure; avoid editing generated files and `build/`.
- When adding pages, place in `lib/pages/` and route via app router; share common UI via `lib/utils/`.
- Update tests and assets paths in `pubspec.yaml` when adding resources.
