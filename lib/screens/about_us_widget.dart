import 'package:flutter/material.dart';
import 'package:gather/components/appbar_widget.dart';
import 'package:gather/theme/app_theme.dart';

class AboutUsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GatherTheme.background,
      appBar: appBarWidget(context, 'About Us'),
      body: SafeArea(
        child: SingleChildScrollView(
          child: GatherResponsiveContainer(
            maxWidth: 680,
            child: Container(
              padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: GatherTheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: GatherTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const GatherLogoBadge(
                  size: 112,
                  padding: 18,
                  borderRadius: 26,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Gather',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: GatherTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Gather is an open source application (under MIT License) to enter data on various weather conditions such as rainfall, river level, groundwater level and tidal levels for the community, as part of the Gather weather data network, built and maintained by EQUINOCT Community Sourced Modelling Solutions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.55,
                    color: GatherTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
                const Divider(color: GatherTheme.border),
                const SizedBox(height: 20),
                Image.asset(
                  'assets/logos/equinoct_logo.png',
                  height: 70,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}
