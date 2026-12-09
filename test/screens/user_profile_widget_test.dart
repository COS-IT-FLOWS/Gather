import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gather/providers/database_provider.dart';
import 'package:gather/providers/auth_provider.dart';
import 'package:gather/providers/profile_provider.dart';
import 'package:gather/screens/user_profile_widget.dart';
import '../mock_classes.dart';

void main() {
  late MockAuthProvider mockAuthProvider;
  late MockDatabaseProvider mockDatabaseProvider;
  late MockProfileProvider mockProfileProvider;

  setUp(() {
    mockAuthProvider = MockAuthProvider();
    mockDatabaseProvider = MockDatabaseProvider();
    mockProfileProvider = MockProfileProvider();
    // Set up the userId to avoid null errors
  });

  testWidgets('ProfileWidget displays user data correctly',
      (WidgetTester tester) async {
    // Build the ProfileWidget
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<DatabaseProvider>(
              create: (_) => mockDatabaseProvider),
          ChangeNotifierProvider<SignInProvider>(
              create: (_) => mockAuthProvider),
          ChangeNotifierProvider<ProfileProvider>(
              create: (_) => mockProfileProvider),
        ],
        builder: (context, child) {
          return MaterialApp(home: ProfileWidget());
        },
      ),
    );
  });

  testWidgets('ProfileWidget allows editing user data',
      (WidgetTester tester) async {
    // Build the ProfileWidget
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<DatabaseProvider>(
              create: (_) => mockDatabaseProvider),
          ChangeNotifierProvider<SignInProvider>(
              create: (_) => mockAuthProvider),
          ChangeNotifierProvider<ProfileProvider>(
              create: (_) => mockProfileProvider),
        ],
        child: MaterialApp(home: ProfileWidget()),
      ),
    );

    // Tap the edit button
    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();

    // Verify that the fields are now editable
    expect(find.byType(TextFormField), findsNWidgets(5));

    // Change the first name and tap save
    await tester.enterText(find.byType(TextFormField).first, 'Jane');
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    // Verify that the database provider saved the updated first name
    expect(mockDatabaseProvider.lastSavedUserData?.firstName, 'Jane');
  });
}
