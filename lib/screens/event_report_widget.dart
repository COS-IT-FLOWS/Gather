import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gather/components/appbar_widget.dart';
import 'package:gather/components/audio_recorder.dart';
import 'package:gather/components/hazard_type_question.dart';
import 'package:gather/models/hazard_data_model.dart';
import 'package:gather/providers/database_provider.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:global_configuration/global_configuration.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class EventReportWidget extends StatefulWidget {
  final ImagePicker picker;
  final GlobalConfiguration config;

  EventReportWidget({required this.picker, required this.config});

  @override
  State<EventReportWidget> createState() => _EventReportWidgetState();
}

class _EventReportWidgetState extends State<EventReportWidget> {
  final List<File> _pickedImages = [];
  String _savedAudioFilePath = '';
  bool _isSubmitting = false;

  final HazardDataModel hazardDataWriteModel = HazardDataModel(hazardType: '');
  final TextEditingController hazardDescriptionController =
      TextEditingController();

  void _updateSavedAudioFilePath(String filePath) {
    setState(() {
      _savedAudioFilePath = filePath;
    });
  }

  Future<void> getImage() async {
    final pickedFiles = await widget.picker.pickMultiImage();
    if (!mounted) return;
    setState(() {
      _pickedImages.addAll(pickedFiles.map((file) => File(file.path)));
    });
  }

  Future<void> takePhoto() async {
    final pickedFile =
        await widget.picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null && mounted) {
      setState(() {
        _pickedImages.add(File(pickedFile.path));
      });
    }
  }

  @override
  void dispose() {
    hazardDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final databaseProvider = context.read<DatabaseProvider>();

    return Scaffold(
      backgroundColor: GatherTheme.background,
      appBar: appBarWidget(context, 'Report Hazard'),
      body: SafeArea(
        child: SingleChildScrollView(
          child: GatherResponsiveContainer(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: GatherTheme.warning.withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: GatherTheme.warning,
                      size: 26,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Report extreme weather phenomena such as floods, flash floods, landslides, heatwaves, etc.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: GatherTheme.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: GatherTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: GatherTheme.border),
                ),
                child: HazardTypeQuestion(
                  onOptionSelected: (selectedOption) {
                    hazardDataWriteModel.hazardType = selectedOption;
                  },
                  config: widget.config,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: GatherTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: GatherTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Photo Evidence',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: GatherTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const Key('photo-upload'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              foregroundColor: GatherTheme.primary,
                              side: const BorderSide(
                                color: GatherTheme.primary,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: getImage,
                            icon: const Icon(Icons.photo_library_outlined,
                                size: 20),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Upload Photo',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const Key('camera-upload'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              foregroundColor: GatherTheme.primary,
                              side: const BorderSide(
                                color: GatherTheme.primary,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: takePhoto,
                            icon: const Icon(Icons.camera_alt_outlined,
                                size: 20),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Open Camera',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      constraints: const BoxConstraints(minHeight: 110),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: GatherTheme.background,
                        border: Border.all(color: GatherTheme.border),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: _pickedImages.isNotEmpty
                          ? GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _pickedImages.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    MediaQuery.sizeOf(context).width >= 600
                                        ? 4
                                        : 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                              ),
                              itemBuilder: (context, index) {
                                final image = _pickedImages[index];
                                return Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(
                                        image,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: GatherTheme.primarySoft,
                                          child: const Icon(
                                            Icons.image_outlined,
                                            color: GatherTheme.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _pickedImages.removeAt(index);
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.close,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            )
                          : const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: GatherTheme.textMuted,
                                    size: 28,
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'No images selected',
                                    style: TextStyle(
                                      color: GatherTheme.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Voice Note (Optional)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: GatherTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    VoiceRecorder(
                        onSavedAudioFilePath: _updateSavedAudioFilePath),
                    const SizedBox(height: 18),
                    const Text(
                      'Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: GatherTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: hazardDescriptionController,
                      maxLines: 4,
                      minLines: 3,
                      keyboardType: TextInputType.multiline,
                      decoration: const InputDecoration(
                        hintText: 'Short description of hazard',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              GatherPrimaryButton(
                key: const Key('submit-report'),
                text: 'Submit',
                isLoading: _isSubmitting,
                onPressed: () async {
                  if ((hazardDataWriteModel.hazardType ?? '').isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select a hazard type first.'),
                        backgroundColor: GatherTheme.warning,
                      ),
                    );
                    return;
                  }

                  setState(() => _isSubmitting = true);
                  try {
                    hazardDataWriteModel.hazardDescription =
                        hazardDescriptionController.text;
                    final hazardId = await databaseProvider
                        .insertHazardEventDataAndGetHazardId(
                            hazardDataWriteModel);
                    final bool ifFilesUploaded =
                        await databaseProvider.uploadFiles(
                      hazardId,
                      _pickedImages,
                      _savedAudioFilePath,
                    );

                    if (!mounted) return;
                    setState(() => _isSubmitting = false);
                    final navigator = Navigator.of(context);

                    if (ifFilesUploaded) {
                      await showDialog<String>(
                        context: context,
                        builder: (BuildContext dialogContext) => AlertDialog(
                          icon: const Icon(
                            Icons.check_circle_rounded,
                            color: GatherTheme.success,
                            size: 44,
                          ),
                          title: const Text('Data Submitted Successfully'),
                          actions: <Widget>[
                            ElevatedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, 'OK'),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                      if (mounted) navigator.pop();
                    } else {
                      await showDialog<String>(
                        context: context,
                        builder: (BuildContext dialogContext) => AlertDialog(
                          title: const Text('Unable to Submit Data'),
                          actions: <Widget>[
                            ElevatedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, 'Retry'),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;
                    setState(() => _isSubmitting = false);
                    await showDialog<String>(
                      context: context,
                      builder: (BuildContext dialogContext) => AlertDialog(
                        title: const Text('Unable to Submit Data'),
                        content: Text(e.toString()),
                        actions: <Widget>[
                          ElevatedButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, 'Retry'),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
          ),
        ),
      ),
    );
  }
}
