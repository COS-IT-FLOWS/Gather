import 'package:flutter/material.dart';
import 'package:gather/providers/auth_provider.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:provider/provider.dart';

final signOutSnackBar = const SnackBar(
  content: Text('You have successfully logged out'),
);

class DrawerWidget extends StatelessWidget {
  const DrawerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SignInProvider>(
      builder: (context, signInProvider, child) {
        return Drawer(
          backgroundColor: GatherTheme.surface,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 36, 20, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [GatherTheme.primaryDark, GatherTheme.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.water_drop_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Gather Menu',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Community Weather Network',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              _DrawerItem(
                icon: Icons.dashboard_outlined,
                title: 'Weather Dashboard',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Launching Soon',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Weather Dashboard is launching soon!'),
                    ),
                  );
                },
              ),
              _DrawerItem(
                icon: Icons.person_outline_rounded,
                title: 'Profile',
                onTap: () {
                  Navigator.pushNamed(context, '/profile');
                },
              ),
              _DrawerItem(
                icon: Icons.info_outline_rounded,
                title: 'About Us',
                onTap: () {
                  Navigator.pushNamed(context, '/about-us');
                },
              ),
              _DrawerItem(
                icon: Icons.support_agent_rounded,
                title: 'Contact Us',
                onTap: () {
                  Navigator.pushNamed(context, '/contact-us');
                },
              ),
              const Divider(height: 16, color: GatherTheme.border),
              _DrawerItem(
                icon: Icons.logout_rounded,
                title: 'Logout',
                iconColor: GatherTheme.error,
                textColor: GatherTheme.error,
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  await signInProvider.signOut();
                  navigator.pushReplacementNamed('/authentication');
                  messenger.showSnackBar(signOutSnackBar);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: ListTile(
        dense: true,
        visualDensity: const VisualDensity(vertical: -1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(
          icon,
          color: iconColor ?? GatherTheme.textSecondary,
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: textColor ?? GatherTheme.textPrimary,
          ),
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
