import 'package:flutter/material.dart';
import 'package:gather/components/appbar_widget.dart';
import 'package:gather/components/floating_camera_widget.dart';
import 'package:gather/theme/app_theme.dart';

class NotificationWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GatherTheme.background,
      appBar: appBarWidget(context, 'Notifications'),
      body: Center(
        child: SingleChildScrollView(
          child: GatherResponsiveContainer(
            maxWidth: 560,
            child: Container(
              padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: GatherTheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: GatherTheme.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: GatherTheme.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: GatherTheme.primary,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'You have 0 notifications',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: GatherTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Weather alerts and community updates will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: GatherTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ),
        ),
      ),
      floatingActionButton: FloatingCameraWidget(),
    );
  }
}
