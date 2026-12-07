# Contributing to Vatsalya

Thank you for your interest in contributing to Vatsalya.

## Branching Model
- `main`: Active integration branch. All feature/fix PRs target `main`.
- `stable`: Production release branch. Merges to `stable` automatically trigger release builds.

## Development Setup
1. Install Flutter (stable channel) and Android SDK.
2. Clone the repository and run `flutter pub get`.
3. Run `flutter analyze` and `flutter test` before opening a pull request.

## Pull Request Guidelines
- Keep PRs focused on a single feature or bug fix.
- Ensure `flutter analyze` passes with 0 errors.
- Add or update unit/widget tests for any behavioral changes.
- Follow the repository's Material 3 theming and localization conventions.
