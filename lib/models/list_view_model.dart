import 'package:flutter/material.dart';
import 'package:gather/screens/home_page_widget.dart' show HomePageWidget;

class HomePageModel {
  final unfocusNode = FocusNode();

  void initState(BuildContext context) {}

  void dispose() {
    unfocusNode.dispose();
  }

  Type get widgetType => HomePageWidget;
}
