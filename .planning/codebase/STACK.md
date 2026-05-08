# Technology Stack

**Analysis Date:** 2026-05-07

## Languages

**Primary:**
- Dart 3.10.4+ - Flutter application source code
- Kotlin - Android platform code
- Swift - iOS platform code
- Java - Android Gradle build configuration

**Secondary:**
- HTML/CSS/JavaScript - Web platform support

## Runtime

**Environment:**
- Flutter 3.18.0+ (stable channel)
- Dart SDK 3.10.4 through <4.0.0

**Package Manager:**
- pub (Dart Package Manager)
- Lockfile: `pubspec.lock` present

## Frameworks

**Core:**
- Flutter 3.18.0+ - UI framework for cross-platform mobile and web applications

**Build System:**
- Gradle 8.x - Android build system
- Xcode build system - iOS platform

**Testing:**
- flutter_test (SDK integrated) - Testing framework for Flutter widgets and unit tests

**Dev Tools:**
- Analysis server (integrated with Dart SDK) - Code analysis
- flutter_lints 6.0.0 - Linting rules for Flutter projects

## Key Dependencies

**Direct:**
- `flutter` (SDK) - Core framework providing Material Design widgets and platform APIs
- `flutter_lints` 6.0.0 - Lint rules enforced during development

**Transitive (Testing/Internal):**
- `flutter_test` (SDK) - Widget testing and unit test infrastructure
- `test_api` 0.7.7 - Test assertion framework
- `matcher` 0.12.17 - Pattern matching for test assertions
- `async` 2.13.1 - Async/await utilities
- `stack_trace` 1.12.1 - Stack trace parsing for debugging

**Memory/Leak Detection:**
- `leak_tracker` 11.0.2 - Runtime memory leak detection
- `leak_tracker_flutter_testing` 3.0.10 - Flutter-specific leak detection in tests
- `leak_tracker_testing` 3.0.2 - Leak tracking test utilities

**Utility Libraries:**
- `path` 1.9.1 - Path manipulation utilities
- `meta` 1.17.0 - Metadata annotations
- `vector_math` 2.2.0 - Vector and matrix math operations
- `material_color_utilities` 0.11.1 - Material Design color utilities

## Configuration

**Environment:**
- No environment variables required in base configuration
- Secrets/API keys: Not currently configured

**Build:**
- `android/app/build.gradle.kts` - Android build configuration using Kotlin DSL
- `android/build.gradle.kts` - Android project-level configuration
- `ios/Podfile` or XCode project - iOS build configuration (managed by Flutter)
- `analysis_options.yaml` - Dart/Flutter analyzer configuration (inherits `flutter_lints/flutter.yaml`)

**Linting:**
- Configuration: `analysis_options.yaml` → `package:flutter_lints/flutter.yaml`
- Rules applied: Flutter-recommended linting rules

## Platform Support

**Development:**
- Target Platforms: Android, iOS, macOS, Linux, Windows, Web
- Build Targets: All six platforms supported via Flutter's cross-platform capabilities

**Production:**
- Mobile: Android (minSdk varies by Flutter version), iOS (minOS varies by Flutter version)
- Desktop: macOS, Linux, Windows
- Web: HTML5-based

## SDK Versions

**Android:**
- Target SDK: Determined by Flutter version (typically Android 34+)
- NDK Version: Managed by Flutter
- Java Version: 17 (source and target compatibility)
- Kotlin JVM Target: 17

**iOS:**
- Minimum SDK: Managed by Flutter (typically iOS 12+)
- XCode Integration: Via Flutter's Gradle plugin

## Project Metadata

**Application:**
- Name: `laminitas`
- Package ID (Android): `com.example.laminitas`
- Version: 0.1.0
- Description: A new Flutter project

---

*Stack analysis: 2026-05-07*
