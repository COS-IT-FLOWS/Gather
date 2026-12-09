import 'package:flutter/material.dart';
import 'package:gather/screens/auth_widget.dart' show AuthenticationWidget;

class AuthenticationModel {
  final unfocusNode = FocusNode();
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;

  void initState(BuildContext context) {
    textFieldFocusNode = FocusNode();
    textController = TextEditingController();
    textControllerValidator = (context, value) {
      if (value == null || value.isEmpty) {
        return 'Please enter a phone number';
      }
      return null;
    };
  }

  void dispose() {
    unfocusNode.dispose();
    textFieldFocusNode?.dispose();
    textController?.dispose();
  }

  // Kept for signature compatibility with any callers referencing the widget type.
  Type get widgetType => AuthenticationWidget;
}
