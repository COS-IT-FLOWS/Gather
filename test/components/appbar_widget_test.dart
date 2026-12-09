import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/components/appbar_widget.dart';

void main() {
  testWidgets('appBarWidget test with context', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (context) => Scaffold(
                appBar: appBarWidget(context, 'Test Title'),
                body: const Center(child: Text('Body')),
              ),
          '/notifications': (context) => Scaffold(
                appBar: appBarWidget(context, 'Notifications'),
                body: const Center(child: Text('Notifications')),
              ),
        },
      ),
    );

    expect(find.byIcon(Icons.notifications), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Test Title'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsNWidgets(2));
    expect(find.byIcon(Icons.notifications), findsNothing);
  });

  testWidgets('GatherAppBar detects Scaffold drawer and hides bell on Notifications',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            drawer: const Drawer(child: Text('Drawer Body')),
            appBar: appBarWidget(ctx, 'Enter Data'),
            body: const SizedBox.shrink(),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.text('EQUINOCT • Weather Network'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            appBar: appBarWidget(ctx, 'Notifications'),
            body: const SizedBox.shrink(),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.notifications), findsNothing);
    expect(find.text('Station & System Updates'), findsOneWidget);
  });

  testWidgets('GatherAppBar scales up proportionally for large phones and tablets',
      (WidgetTester tester) async {
    expect(GatherAppBar(title: 'Compact', viewportWidth: 360).preferredSize.height, 69);
    expect(GatherAppBar(title: 'Standard', viewportWidth: 390).preferredSize.height, 75);
    expect(GatherAppBar(title: 'Big Mobile', viewportWidth: 430).preferredSize.height, 81);
    expect(GatherAppBar(title: 'Tablet', viewportWidth: 768).preferredSize.height, 87);
    expect(GatherAppBar(title: 'Large Tablet', viewportWidth: 1024).preferredSize.height, 93);

    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            drawer: const Drawer(child: Text('Menu')),
            appBar: appBarWidget(ctx, 'Enter Data'),
            body: const SizedBox.shrink(),
          ),
        ),
      ),
    );

    final bigMobileAppBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(bigMobileAppBar.toolbarHeight, 80);

    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            drawer: const Drawer(child: Text('Menu')),
            appBar: appBarWidget(ctx, 'Enter Data'),
            body: const SizedBox.shrink(),
          ),
        ),
      ),
    );

    final tabletAppBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(tabletAppBar.toolbarHeight, 92);
  });
}
