# Testing Patterns

**Analysis Date:** 2026-05-07

## Test Framework

**Runner:**
- `flutter_test` (direct dev dependency in `pubspec.yaml`)
- Configuration: Built-in, no separate config file required

**Assertion Library:**
- `flutter_test` provides `expect()` and matcher library
- Standard Dart `test` package matchers included
- Example: `expect(value, equals(expected))`

**Run Commands:**
```bash
flutter test              # Run all tests in test/ directory
flutter test --watch     # Watch mode - rerun on changes
flutter test --coverage  # Run with coverage reporting
flutter test test/widget_test.dart  # Run specific test file
flutter test -k pattern  # Run tests matching pattern
```

## Test File Organization

**Location:**
- Co-located in separate `test/` directory at project root (not yet created)
- Dart testing convention: `test/` directory parallel to `lib/` directory

**Naming:**
- Test files: `*_test.dart`
- Widget tests: `*_widget_test.dart`
- Unit tests: `*_unit_test.dart` or just `*_test.dart`
- Examples:
  - `lib/main.dart` → `test/main_test.dart`
  - `lib/widgets/custom_button.dart` → `test/widgets/custom_button_test.dart`
  - `lib/services/api_service.dart` → `test/services/api_service_test.dart`

**Structure:**
```
test/
├── unit/                    # Unit tests
│   ├── models_test.dart
│   └── services_test.dart
├── widget/                  # Widget tests
│   ├── main_test.dart
│   └── screens_test.dart
├── integration/             # Integration tests
│   └── app_test.dart
└── fixtures/                # Test data and mocks
    ├── mock_models.dart
    └── test_data.dart
```

## Test Structure

**Suite Organization:**
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:laminitas/main.dart';

void main() {
  group('MainApp Widget', () {
    testWidgets('displays Hello World text', (WidgetTester tester) async {
      await tester.pumpWidget(const MainApp());
      expect(find.text('Hello World!'), findsOneWidget);
    });

    testWidgets('has Material Design', (WidgetTester tester) async {
      await tester.pumpWidget(const MainApp());
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
```

**Patterns:**
- Use `group()` to organize related tests
- Use `testWidgets()` for widget tests (requires `WidgetTester`)
- Use `test()` for unit tests (no widget interaction)
- Setup: Arrange-Act-Assert pattern in each test
- Teardown: Use `addTearDown()` or `setUp()` fixture for cleanup

**Setup Pattern:**
```dart
void main() {
  group('MyService', () {
    late MyService service;

    setUp(() {
      service = MyService();
    });

    tearDown(() {
      service.dispose();
    });

    test('does something', () {
      expect(service.method(), equals(expected));
    });
  });
}
```

**Async Pattern:**
```dart
testWidgets('async operation completes', (WidgetTester tester) async {
  await tester.pumpWidget(MyWidget());
  
  // Trigger async operation
  await tester.tap(find.byIcon(Icons.add));
  
  // Wait for first frame
  await tester.pumpAndSettle();
  
  // Verify result
  expect(find.text('Result'), findsOneWidget);
});
```

## Mocking

**Framework:**
- `mockito` (add as dev dependency: `flutter pub add --dev mockito`)
- Manual mocking for simple cases
- Use `when()` and `thenReturn()` for stubbing

**Patterns:**
```dart
import 'package:mockito/mockito.dart';

class MockUserService extends Mock implements UserService {}

void main() {
  group('UserRepository', () {
    late MockUserService mockService;

    setUp(() {
      mockService = MockUserService();
    });

    test('fetches user successfully', () async {
      // Stub
      when(mockService.getUser('123'))
          .thenAnswer((_) async => User(id: '123', name: 'John'));

      // Act
      final user = await mockService.getUser('123');

      // Assert
      expect(user.name, equals('John'));
      verify(mockService.getUser('123')).called(1);
    });
  });
}
```

**What to Mock:**
- External API calls and services
- Database operations
- Platform-specific functionality
- Time-dependent operations (clocks)
- File system operations

**What NOT to Mock:**
- Business logic that needs testing
- Data models and value objects
- Widget behavior and state changes (unless specifically testing isolation)
- Utility functions and helpers

## Fixtures and Factories

**Test Data:**
```dart
// test/fixtures/test_data.dart
User createTestUser({
  String id = '1',
  String name = 'Test User',
  String email = 'test@example.com',
}) {
  return User(id: id, name: name, email: email);
}

// Usage in tests
test('user has correct name', () {
  final user = createTestUser(name: 'John');
  expect(user.name, equals('John'));
});
```

**Location:**
- `test/fixtures/` directory for test data factories
- `test/mocks/` directory for mock implementations
- Keep fixtures close to the code they support

## Coverage

**Requirements:** No coverage enforcement configured yet
- Can be added to CI/CD pipeline
- Recommended: 80%+ coverage for core business logic
- Use `flutter test --coverage` to generate coverage report

**View Coverage:**
```bash
flutter test --coverage

# Generate HTML report (requires lcov)
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## Test Types

**Unit Tests:**
- Scope: Individual functions, classes, business logic
- No widget interaction
- Fast execution
- Use `test()` function
- Example: Testing service methods, calculation functions, state management

**Widget Tests:**
- Scope: Individual widgets and widget interactions
- No real device/emulator required
- Use `testWidgets()` function with `WidgetTester`
- Pump widgets into test harness: `await tester.pumpWidget(widget)`
- Find widgets: `find.byType()`, `find.byIcon()`, `find.text()`
- Interact: `await tester.tap()`, `await tester.enterText()`

**Integration Tests:**
- Scope: Full app workflows and multi-screen navigation
- Run on real device or emulator
- Located in `integration_test/` directory
- Use `integration_test/driver.dart` and `testDriver()` pattern
- Currently not set up in this project

## Common Patterns

**Async Testing:**
```dart
test('async operation completes', () async {
  final future = service.fetchData();
  
  // Option 1: await directly
  final result = await future;
  expect(result, isNotNull);
  
  // Option 2: use expectLater for Futures
  expectLater(future, completes);
});

test('stream emits values', () async {
  final stream = service.dataStream;
  
  expect(
    stream,
    emitsInOrder([
      'value1',
      'value2',
      emitsDone,
    ]),
  );
});
```

**Error Testing:**
```dart
test('throws on invalid input', () {
  expect(
    () => service.process(null),
    throwsArgumentError,
  );
});

test('returns error result on failure', () async {
  when(api.fetchData()).thenThrow(Exception('Network error'));
  
  expect(
    () => service.getData(),
    throwsException,
  );
});
```

**Widget Testing Patterns:**
```dart
testWidgets('button tap triggers callback', (WidgetTester tester) async {
  int tapCount = 0;
  
  await tester.pumpWidget(
    MaterialApp(
      home: MyButton(onPressed: () => tapCount++),
    ),
  );
  
  await tester.tap(find.byType(ElevatedButton));
  expect(tapCount, equals(1));
});

testWidgets('text input updates state', (WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  
  await tester.enterText(find.byType(TextField), 'Hello');
  await tester.pumpAndSettle();
  
  expect(find.text('Hello'), findsOneWidget);
});
```

---

*Testing analysis: 2026-05-07*
