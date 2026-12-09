import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/models/list_view_model.dart';

void main() {
  testWidgets('HomePageModel initializes and disposes correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));
    final homePageModel = HomePageModel();

    homePageModel.initState(tester.element(find.byType(SizedBox)));
    expect(homePageModel.unfocusNode, isNotNull);

    homePageModel.dispose();
    expect(homePageModel.unfocusNode, isNotNull);
    expect(homePageModel.unfocusNode.hasFocus, isFalse);
  });
}
