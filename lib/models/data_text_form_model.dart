import 'package:flutter/material.dart';
import '../components/data_text_form_widget.dart' show DataTextFormWidget;

class DataTextFormModel {
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;

  void initState(BuildContext context) {}

  void onUpdate() {}

  void maybeDispose() {
    dispose();
  }

  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();
  }

  Type get widgetType => DataTextFormWidget;
}
