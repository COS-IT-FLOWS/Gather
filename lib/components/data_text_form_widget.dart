import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gather/models/data_text_form_model.dart';
import 'package:gather/providers/database_provider.dart';
import 'package:gather/providers/datetime_provider.dart';
import 'package:gather/providers/profile_provider.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:global_configuration/global_configuration.dart';
import 'package:provider/provider.dart';

export 'package:gather/models/data_text_form_model.dart';

class DataTextFormWidget extends StatefulWidget {
  const DataTextFormWidget({
    super.key,
    this.paramType,
    this.unitType,
  });

  final String? paramType;
  final String? unitType;

  @override
  State<DataTextFormWidget> createState() => _DataTextFormWidgetState();
}

class _DataTextFormWidgetState extends State<DataTextFormWidget> {
  late DataTextFormModel _model;
  final TextEditingController _dateTextController = TextEditingController();
  final TextEditingController _timeTextController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _model = DataTextFormModel();
    _model.initState(context);
    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dateTimeProvider = context.read<DateTimeProvider>();
    _dateTextController.text =
        dateTimeProvider.getDateString(dateTimeProvider.selectedDate);
    _timeTextController.text =
        dateTimeProvider.getTimeString(dateTimeProvider.selectedTime);
  }

  @override
  void dispose() {
    _dateTextController.dispose();
    _timeTextController.dispose();
    _model.maybeDispose();
    super.dispose();
  }

  String _resolveDisplayName(String? parameterType) {
    if (parameterType != null) {
      final dynamic configured = GlobalConfiguration()
          .getDeepValue('DISPLAY_NAME_PARAMS:$parameterType');
      if (configured != null && configured.toString().isNotEmpty) {
        return configured.toString();
      }
    }
    return 'parameter';
  }

  @override
  Widget build(BuildContext context) {
    final dateTimeProvider = context.read<DateTimeProvider>();
    final databaseProvider = context.read<DatabaseProvider>();
    final profileProvider = context.read<ProfileProvider>();

    final String? parameterType = widget.paramType;
    final dynamic configuredPrefix = GlobalConfiguration()
        .getDeepValue('STATION_ID_TEMPLATE:$parameterType');
    final String stationIdPrefix =
        configuredPrefix != null ? configuredPrefix.toString() : 'TEST';

    final List<dynamic> stationIds = profileProvider.stationIds ?? [];
    final dynamic matchedId = stationIds.cast<dynamic>().firstWhere(
          (id) => id.toString().contains(stationIdPrefix),
          orElse: () => null,
        );
    final String? selectedStationId = matchedId?.toString();

    if (selectedStationId == null) {
      return AlertDialog(
        title: const Text('No Station ID Found'),
        content: const Text('Please select a valid station ID'),
        actions: <Widget>[
          ElevatedButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    }

    final displayName = _resolveDisplayName(parameterType);

    return Form(
      key: _formKey,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: GatherTheme.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: GatherTheme.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: GatherTheme.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: GatherTheme.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        selectedStationId,
                        style: const TextStyle(
                          color: GatherTheme.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: GatherTheme.background,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: GatherTheme.border, width: 1.5),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _model.textController,
                          focusNode: _model.textFieldFocusNode,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            hintText: '0.0',
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: GatherTheme.textPrimary,
                          ),
                          textAlign: TextAlign.end,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a value';
                            }
                            if (double.tryParse(value.trim()) == null) {
                              return 'Enter a valid number';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: GatherTheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: GatherTheme.border),
                        ),
                        child: Text(
                          widget.unitType ?? 'unit',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: GatherTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Observation Date & Time',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GatherTheme.textSecondary,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        dateTimeProvider.setNow();
                        setState(() {
                          _dateTextController.text = dateTimeProvider
                              .getDateString(dateTimeProvider.selectedDate);
                          _timeTextController.text = dateTimeProvider
                              .getTimeString(dateTimeProvider.selectedTime);
                        });
                      },
                      icon: const Icon(Icons.schedule, size: 16),
                      label: const Text('Set Now'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dateTextController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.calendar_today_outlined,
                              size: 18, color: GatherTheme.primary),
                          labelText: 'Date',
                        ),
                        onTap: () async {
                          final selectedDate = await showDatePicker(
                            context: context,
                            initialDate: dateTimeProvider.selectedDate,
                            firstDate: DateTime.now()
                                .subtract(const Duration(days: 30)),
                            lastDate: DateTime.now(),
                          );
                          if (selectedDate != null) {
                            dateTimeProvider.selectDate(selectedDate);
                            _dateTextController.text =
                                dateTimeProvider.getDateString(selectedDate);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _timeTextController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.access_time_outlined,
                              size: 18, color: GatherTheme.primary),
                          labelText: 'Time',
                        ),
                        onTap: () async {
                          final selectedTime = await showTimePicker(
                            context: context,
                            initialTime: dateTimeProvider.selectedTime,
                          );
                          if (selectedTime != null) {
                            dateTimeProvider.selectTime(selectedTime);
                            _timeTextController.text =
                                dateTimeProvider.getTimeString(selectedTime);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                GatherPrimaryButton(
                  text: 'Submit',
                  isLoading: _isSubmitting,
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    setState(() => _isSubmitting = true);

                    final DateTime timeStamp =
                        dateTimeProvider.getSelectedDateTime();
                    final double parameterValue =
                        double.parse(_model.textController!.text.trim());

                    final bool ifSuccess =
                        await databaseProvider.insertWeatherData(
                      parameterType,
                      timeStamp,
                      selectedStationId,
                      parameterValue,
                    );

                    if (!mounted) return;
                    setState(() => _isSubmitting = false);
                    final navigator = Navigator.of(context);

                    if (ifSuccess) {
                      await showDialog<String>(
                        context: context,
                        builder: (BuildContext dialogContext) => AlertDialog(
                          icon: const Icon(
                            Icons.check_circle_rounded,
                            color: GatherTheme.success,
                            size: 44,
                          ),
                          title: const Text('Data Submitted Successfully'),
                          content: Text(
                            '$parameterValue ${widget.unitType ?? ''} recorded for $selectedStationId.',
                            textAlign: TextAlign.center,
                          ),
                          actions: <Widget>[
                            ElevatedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, 'OK'),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                      if (mounted) {
                        navigator.pop();
                      }
                    } else {
                      await showDialog<String>(
                        context: context,
                        builder: (BuildContext dialogContext) => AlertDialog(
                          icon: const Icon(
                            Icons.error_outline_rounded,
                            color: GatherTheme.error,
                            size: 44,
                          ),
                          title: const Text('Submission Failed'),
                          content: Text(
                            databaseProvider.lastError ??
                                'Could not save observation. Please check your connection and try again.',
                          ),
                          actions: <Widget>[
                            ElevatedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, 'OK'),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
