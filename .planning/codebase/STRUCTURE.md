# Codebase Structure

**Analysis Date:** 2026-05-07

## Directory Layout

```
laminitas/
├── lib/                    # Dart application source code
├── android/                # Android-specific native code and Gradle build
├── ios/                    # iOS-specific Swift/Objective-C code and Xcode project
├── macos/                  # macOS-specific Swift code and Xcode project
├── linux/                  # Linux-specific C++ code and CMake build
├── windows/                # Windows-specific C++ code and CMake build
├── web/                    # Web platform HTML, manifest, and icons
├── pubspec.yaml            # Project manifest and dependency configuration
├── pubspec.lock            # Locked dependency versions
├── analysis_options.yaml   # Linting configuration
└── .metadata               # Flutter project metadata and migration tracking
```

## Directory Purposes

**lib:**
- Purpose: All Dart/Flutter application source code
- Contains: Widgets, business logic, services, models (when added)
- Key files: `lib/main.dart` (entry point)

**android:**
- Purpose: Android platform-specific configuration, native code, and build setup
- Contains: Gradle build files, Kotlin/Java Android app code, Android manifest
- Key files: `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`

**ios:**
- Purpose: iOS platform-specific configuration, native code, and Xcode project
- Contains: Swift/Objective-C app delegate, Xcode project files, Info.plist
- Key files: `ios/Runner/AppDelegate.swift`, `ios/Runner.xcodeproj/project.pbxproj`

**macos:**
- Purpose: macOS desktop platform-specific configuration and native code
- Contains: Swift app delegate, Xcode project files, entitlements
- Key files: `macos/Runner/AppDelegate.swift`, `macos/Runner/MainFlutterWindow.swift`

**linux:**
- Purpose: Linux desktop platform-specific configuration and native C++ code
- Contains: CMake build configuration, C++ entry point, GTK integration
- Key files: `linux/CMakeLists.txt`, `linux/runner/main.cc`

**windows:**
- Purpose: Windows desktop platform-specific configuration and native C++ code
- Contains: CMake build configuration, C++ Win32 window management
- Key files: `windows/CMakeLists.txt`, `windows/runner/main.cpp`

**web:**
- Purpose: Web platform assets and HTML hosting configuration
- Contains: index.html entry point, manifest.json, favicon, app icons
- Key files: `web/index.html`, `web/manifest.json`

## Key File Locations

**Entry Points:**
- `lib/main.dart`: Application entrypoint - initializes Flutter app and renders root widget
- `android/app/src/main/kotlin/com/example/laminitas/MainActivity.kt`: Android entry point
- `ios/Runner/AppDelegate.swift`: iOS entry point
- `macos/Runner/MainFlutterWindow.swift`: macOS entry point
- `web/index.html`: Web entry point

**Configuration:**
- `pubspec.yaml`: Project name, version, dependencies, and build configuration
- `pubspec.lock`: Locked versions of all transitive dependencies
- `analysis_options.yaml`: Linting rules (inherits from flutter_lints package)
- `.metadata`: Flutter project type and migration tracking metadata

**Core Logic:**
- `lib/main.dart`: Currently contains MainApp widget definition and Material UI structure

## Naming Conventions

**Files:**
- Dart files: snake_case (e.g., `main.dart`, `user_model.dart`)
- Class names within files: PascalCase (e.g., `MainApp`, `UserModel`)
- Private classes/functions: Prefix with underscore (e.g., `_PrivateWidget`)

**Directories:**
- Lowercase with underscores for multi-word dirs (e.g., `lib/models/`, `lib/services/`)
- Platform-specific: `android/`, `ios/`, `macos/`, `linux/`, `windows/`, `web/`

## Where to Add New Code

**New Feature:**
- Primary code: Create feature-specific directory under `lib/` (e.g., `lib/features/user_profile/`)
- Tests: Co-locate with code as `*.test.dart` or create `test/features/user_profile/` directory
- Structure: `lib/features/{feature_name}/` with subdirectories for `screens/`, `widgets/`, `models/`, `providers/`

**New Component/Module:**
- Implementation: Create directory under `lib/` following domain organization (e.g., `lib/widgets/`, `lib/screens/`)
- Convention: Export public API through barrel file `lib/{module}/index.dart` or similar

**Utilities:**
- Shared helpers: `lib/utils/` or `lib/common/` for cross-feature utilities
- Example structure: `lib/utils/extensions/`, `lib/utils/constants/`, `lib/utils/validators/`

**Models/Data Classes:**
- Data models: `lib/models/` or feature-specific `lib/features/{name}/models/`
- API/server models: `lib/models/api/` with corresponding serialization code

**State Management (when needed):**
- Provider pattern: `lib/providers/` with `ChangeNotifier` or `StateNotifier` classes
- Service layer: `lib/services/` for API, database, storage abstractions

## Special Directories

**android/app/src:**
- Purpose: Android source, resources, and manifest
- Generated: Partially (generated_plugin_registrant.kt)
- Committed: Configuration and custom code committed, generated files excluded

**ios/Flutter:**
- Purpose: Flutter framework integration and generated plugin registrants
- Generated: Yes - automatically created and updated by Flutter tooling
- Committed: No - typically in .gitignore, regenerated on pub get

**web/:**
- Purpose: Web platform assets and hosting configuration
- Generated: Partially (index.html template)
- Committed: Yes - web assets and configuration are committed

**.dart_tool/:**
- Purpose: Build cache, dependency analysis, generated code
- Generated: Yes - automatically created and updated
- Committed: No - always in .gitignore

---

*Structure analysis: 2026-05-07*
