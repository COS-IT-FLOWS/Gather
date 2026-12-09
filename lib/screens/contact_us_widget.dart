import 'package:flutter/material.dart';
import 'package:gather/components/appbar_widget.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:global_configuration/global_configuration.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatelessWidget {
  final Future<Map<String, dynamic>> Function()? loadContactDetails;

  ContactUsPage({this.loadContactDetails});

  Future<void> _launchUri(String uriString) async {
    final uri = Uri.tryParse(uriString);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: loadContactDetails != null
          ? loadContactDetails!()
          : _loadContactDetails(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: appBarWidget(context, 'Contact Us'),
            body: const Center(
              child: CircularProgressIndicator(color: GatherTheme.primary),
            ),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            appBar: appBarWidget(context, 'Contact Us', showNotifications: false),
            body: Center(
              child: Text('Error: ${snapshot.error}'),
            ),
          );
        } else if (snapshot.hasData) {
          final contactDetails = snapshot.data!;
          final whatsappNumber = contactDetails['WHATSAPP']?.toString() ?? '';
          final phoneNumber = contactDetails['PHONE']?.toString() ?? '';
          final emailAddress = contactDetails['EMAIL']?.toString() ?? '';

          if (whatsappNumber.isEmpty &&
              phoneNumber.isEmpty &&
              emailAddress.isEmpty) {
            return Scaffold(
              appBar:
                  appBarWidget(context, 'Contact Us', showNotifications: false),
              body: const Center(child: Text('No data available')),
            );
          }

          return Scaffold(
            backgroundColor: GatherTheme.background,
            appBar: appBarWidget(context, 'Contact Us'),
            body: SafeArea(
              child: SingleChildScrollView(
                child: GatherResponsiveContainer(
                  maxWidth: 680,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Need help with station IDs or reporting?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: GatherTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Reach out to the EQUINOCT Gather support team directly.',
                        style: TextStyle(
                          fontSize: 14,
                          color: GatherTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _ContactCard(
                        icon: Icons.chat_bubble_outline_rounded,
                        iconColor: const Color(0xFF16A34A),
                        subtitle: 'WhatsApp',
                        value: whatsappNumber,
                        onTap: () {
                          final digits =
                              whatsappNumber.replaceAll(RegExp(r'[^0-9]'), '');
                          if (digits.isNotEmpty) {
                            _launchUri('https://wa.me/$digits');
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      _ContactCard(
                        icon: Icons.phone_outlined,
                        iconColor: GatherTheme.primary,
                        subtitle: 'Phone',
                        value: phoneNumber,
                        onTap: () {
                          if (phoneNumber.isNotEmpty) {
                            _launchUri('tel:$phoneNumber');
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      _ContactCard(
                        icon: Icons.email_outlined,
                        iconColor: GatherTheme.warning,
                        subtitle: 'Email',
                        value: emailAddress,
                        onTap: () {
                          if (emailAddress.isNotEmpty) {
                            _launchUri('mailto:$emailAddress');
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        } else {
          return Scaffold(
            appBar:
                appBarWidget(context, 'Contact Us', showNotifications: false),
            body: const Center(child: Text('No data available')),
          );
        }
      },
    );
  }

  Future<Map<String, dynamic>> _loadContactDetails() async {
    return Map<String, dynamic>.from(
      GlobalConfiguration().getValue('CONTACT_US') as Map? ?? {},
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String subtitle;
  final String value;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.iconColor,
    required this.subtitle,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GatherTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: GatherTheme.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        horizontalTitleGap: 12,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: GatherTheme.textSecondary,
          ),
        ),
        title: SelectableText(
          value,
          onTap: onTap,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: GatherTheme.textPrimary,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.open_in_new_rounded, size: 20),
          color: GatherTheme.textSecondary,
          onPressed: onTap,
        ),
      ),
    );
  }
}
