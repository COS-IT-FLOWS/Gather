import 'package:flutter/material.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:global_configuration/global_configuration.dart';

class HazardTypeQuestion extends StatefulWidget {
  final Function(String) onOptionSelected;
  final GlobalConfiguration config;

  HazardTypeQuestion({required this.onOptionSelected, required this.config});

  @override
  State<HazardTypeQuestion> createState() => _HazardTypeQuestionState();
}

class _HazardTypeQuestionState extends State<HazardTypeQuestion> {
  String _selectedOption = '';
  Map<String, dynamic> _hazardTypeData = {};

  Map<String, dynamic> get hazardTypeData => _hazardTypeData;

  @override
  void initState() {
    super.initState();
    _loadOptionsFromConfig(widget.config);
  }

  void _loadOptionsFromConfig(GlobalConfiguration configuration) {
    final Map<String, dynamic>? hazardTypeData =
        configuration.getValue('HAZARD_TYPES') as Map<String, dynamic>?;
    if (hazardTypeData != null) {
      _hazardTypeData = hazardTypeData;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String question =
        (_hazardTypeData['QUESTION'] ?? 'Select type of hazard event:')
            .toString();
    final List<dynamic> options =
        (_hazardTypeData['OPTIONS'] as List<dynamic>?) ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          textAlign: TextAlign.left,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: GatherTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        ...options.map((option) {
          final value = option['value'].toString();
          final text = option['text'].toString();
          final isSelected = _selectedOption == value;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color:
                  isSelected ? GatherTheme.primarySoft : GatherTheme.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isSelected ? GatherTheme.primary : GatherTheme.border,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: RadioListTile<String>(
                dense: true,
                activeColor: GatherTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                title: Text(
                  text,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: GatherTheme.textPrimary,
                  ),
                ),
                value: value,
                groupValue: _selectedOption,
                onChanged: (selected) {
                  if (selected == null) return;
                  setState(() {
                    _selectedOption = selected;
                  });
                  widget.onOptionSelected(_selectedOption);
                },
              ),
            ),
          );
        }),
      ],
    );
  }
}
