# Coding Conventions

**Analysis Date:** 2026-05-07

## Naming Patterns

**Files:**
- Snake case: `main.dart`, `analysis_options.yaml`
- Widget files: Single widget per file, named after the widget class
- Service/utility files: Lowercase with underscores (e.g., `user_service.dart`)

**Classes:**
- PascalCase: `MainApp`, `MyWidget`
- StatefulWidget and StatelessWidget follow PascalCase: `MyStatelessWidget`, `MyStatefulWidget`
- Private classes prefixed with underscore: `_PrivateWidget`

**Functions and Methods:**
- camelCase: `build()`, `initState()`, `buildUI()`
- Private functions prefixed with underscore: `_handleTap()`, `_buildContent()`

**Variables:**
- camelCase: `mainApp`, `context`, `isLoading`
- Constants in camelCase with const keyword: `const String appTitle = 'Laminitas'`
- Private variables prefixed with underscore: `_internalState`, `_privateField`

**Types:**
- PascalCase for classes and type definitions: `Widget`, `State`, `BuildContext`
- Generic types: `List<String>`, `Map<String, dynamic>`, `Future<void>`

## Code Style

**Formatting:**
- Uses Dart formatting standards with `flutter format` command
- Line length: 80 characters (Flutter default)
- Indentation: 2 spaces
- No trailing commas required but encouraged for multi-line collections

**Linting:**
- Tool: `flutter_lints` v6.0.0 (direct dev dependency in `pubspec.yaml`)
- Configuration: `include: package:flutter_lints/flutter.yaml` in `analysis_options.yaml`
- Linting rules: Follows Flutter recommended rules from flutter_lints package
- Run linter: `flutter analyze`

## Import Organization

**Order:**
1. Dart SDK imports: `import 'dart:async';`, `import 'dart:convert';`
2. Flutter framework imports: `import 'package:flutter/material.dart';`, `import 'package:flutter/widgets.dart';`
3. Package imports: `import 'package:provider/provider.dart';`
4. Relative imports: `import '../models/user.dart';`, `import './widgets/custom_widget.dart';`

**Path Aliases:**
- Not currently configured in this project
- Can be added to `pubspec.yaml` under `dependencies` with path specifications

## Error Handling

**Patterns:**
- Use try-catch for asynchronous operations: `try { await someAsync(); } catch (e) { print(e); }`
- Rethrow for propagation: `catch (e) { rethrow; }`
- Use Flutter's error handling in build methods with error widgets
- Error callbacks in widgets: `onError: (error) { print(error); }`

## Logging

**Framework:** `print()` or `debugPrint()` for development logging
- Use `print()` for simple outputs
- Use `debugPrint()` for debug-mode-only logging: `debugPrint('Debug message');`
- For production, consider packages like `logger` or `sentry`

**Patterns:**
- Log before significant state changes: `debugPrint('Building $this');`
- Log errors with context: `catch (e) { debugPrint('Error in method: $e'); }`
- Avoid logging sensitive data (API keys, tokens, personal data)

## Comments

**When to Comment:**
- Complex business logic requiring explanation
- Non-obvious workarounds or hacks
- Intentional limitations or design decisions
- Public API documentation

**JSDoc/TSDoc:**
- Dart uses doc comments: `/// Single-line documentation`
- Multi-line doc comments:
  ```dart
  /// Summary of the function.
  ///
  /// Longer description with details about behavior,
  /// parameters, and return values.
  ```
- Document public classes and methods
- Use `[reference]` to reference other symbols
- Use ````dart code snippets ```

## Function Design

**Size:** 
- Keep functions under 50 lines when possible
- Extract helper methods for repeated logic
- Single responsibility principle

**Parameters:**
- Use named parameters for functions with multiple arguments
- Make optional parameters named (using `{}`): `Widget build(BuildContext context, {String? title})`
- Use `required` keyword for mandatory named parameters: `Widget build({required BuildContext context})`

**Return Values:**
- Be explicit about return types: `void`, `Widget`, `Future<String>`
- Return `const` widgets when possible for performance
- Use `Future<T>` for asynchronous operations
- Use `Stream<T>` for continuous data flows

## Widget Structure

**Stateless Widgets:**
- Override only `build()` method
- Keep constructor simple
- Mark immutable: `const MainApp({super.key})`
- Example from `lib/main.dart`:
  ```dart
  class MainApp extends StatelessWidget {
    const MainApp({super.key});

    @override
    Widget build(BuildContext context) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Hello World!'),
          ),
        ),
      );
    }
  }
  ```

**Stateful Widgets:**
- Separate widget class from state class
- Name state class with underscore prefix: `class _MainAppState extends State<MainApp>`
- Initialize state in `initState()`
- Clean up resources in `dispose()`

## Module Design

**Exports:**
- Export public APIs from lib files using barrel exports
- Use `part of` for organizing large files
- Keep private members with underscore prefix

**Barrel Files:**
- Create `exports.dart` or similar for package-level exports
- Example: `export 'models/user.dart'; export 'services/api.dart';`

---

*Convention analysis: 2026-05-07*
