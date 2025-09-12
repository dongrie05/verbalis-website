2025-09-12T09:40:00Z — Step 1: Initialize Flutter repo and dependencies

Files created/modified:
- pubspec.yaml (add dependencies, SDK range, assets)
- lib/main.dart (Material 3, pt-PT localizations)
- README.md (basic quickstart and CI placeholder)

Notes:
- Flutter 3.35.3 stable, Dart 3.9.2. SDK set to ">=3.9.0 <4.0.0".
  Adjusted to ^3.9.0 per pub recommendation. Pinned intl to ^0.20.2 for SDK pin.

2025-09-12T09:45:00Z — Step 2: Configure analysis options (strict)

Files modified:
- analysis_options.yaml (enable stricter rules, exclude generated code)

Result:
- flutter analyze returns 0 issues by default.

