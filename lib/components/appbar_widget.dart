import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gather/theme/app_theme.dart';

const Map<String, String> _routeSubtitles = {
  'Enter Data': 'EQUINOCT • Weather Network',
  'Report Hazard': 'Extreme Weather Alert',
  'Notifications': 'Station & System Updates',
  'User Profile': 'Observer Account',
  'Contact Us': 'Support & Station Help',
  'About Us': 'EQUINOCT Community Solutions',
  'Enter OTP': 'Phone Verification',
};

/// Responsive sizing tokens for the top bar across compact phones,
/// large phones, and tablets.
class GatherTopBarMetrics {
  final double toolbarHeight;
  final double horizontalPadding;
  final double buttonSize;
  final double buttonRadius;
  final double iconSize;
  final double logoSize;
  final double logoPadding;
  final double logoRadius;
  final double titleSize;
  final double subtitleSize;
  final double titleGap;

  const GatherTopBarMetrics({
    required this.toolbarHeight,
    required this.horizontalPadding,
    required this.buttonSize,
    required this.buttonRadius,
    required this.iconSize,
    required this.logoSize,
    required this.logoPadding,
    required this.logoRadius,
    required this.titleSize,
    required this.subtitleSize,
    required this.titleGap,
  });

  factory GatherTopBarMetrics.forWidth(double width) {
    if (width >= 900) {
      return const GatherTopBarMetrics(
        toolbarHeight: 92,
        horizontalPadding: 32,
        buttonSize: 50,
        buttonRadius: 15,
        iconSize: 24,
        logoSize: 48,
        logoPadding: 8,
        logoRadius: 14,
        titleSize: 23.5,
        subtitleSize: 13.5,
        titleGap: 14,
      );
    }
    if (width >= 600) {
      return const GatherTopBarMetrics(
        toolbarHeight: 86,
        horizontalPadding: 24,
        buttonSize: 48,
        buttonRadius: 14,
        iconSize: 23,
        logoSize: 46,
        logoPadding: 8,
        logoRadius: 13,
        titleSize: 22,
        subtitleSize: 13,
        titleGap: 14,
      );
    }
    if (width >= 410) {
      return const GatherTopBarMetrics(
        toolbarHeight: 80,
        horizontalPadding: 18,
        buttonSize: 46,
        buttonRadius: 14,
        iconSize: 22,
        logoSize: 42,
        logoPadding: 7,
        logoRadius: 12,
        titleSize: 21,
        subtitleSize: 12.5,
        titleGap: 12,
      );
    }
    if (width >= 380) {
      return const GatherTopBarMetrics(
        toolbarHeight: 74,
        horizontalPadding: 16,
        buttonSize: 44,
        buttonRadius: 13,
        iconSize: 21,
        logoSize: 40,
        logoPadding: 7,
        logoRadius: 12,
        titleSize: 19.5,
        subtitleSize: 12,
        titleGap: 12,
      );
    }
    return const GatherTopBarMetrics(
      toolbarHeight: 68,
      horizontalPadding: 14,
      buttonSize: 42,
      buttonRadius: 12,
      iconSize: 20,
      logoSize: 36,
      logoPadding: 6,
      logoRadius: 11,
      titleSize: 18,
      subtitleSize: 11.5,
      titleGap: 10,
    );
  }

  static GatherTopBarMetrics forContext(BuildContext context) {
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 390;
    return GatherTopBarMetrics.forWidth(width);
  }
}

/// Frosted squircle icon button matching the architectural top bar.
class GatherTopBarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final double size;
  final double borderRadius;
  final double iconSize;
  final bool showAccentDot;

  const GatherTopBarButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.backgroundColor = const Color(0xFFF8FAFC),
    this.borderColor = GatherTheme.border,
    this.iconColor = GatherTheme.textPrimary,
    this.size = 44,
    this.borderRadius = 13,
    this.iconSize = 21,
    this.showAccentDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: BoxConstraints.tightFor(width: size, height: size),
            icon: Icon(icon, size: iconSize),
            color: iconColor,
            tooltip: tooltip,
            onPressed: onPressed,
          ),
          if (showAccentDot)
            Positioned(
              top: size * 0.18,
              right: size * 0.18,
              child: IgnorePointer(
                child: Container(
                  width: 7.5,
                  height: 7.5,
                  decoration: BoxDecoration(
                    color: GatherTheme.tertiary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Architectural translucent top bar that scales cleanly from compact mobile
/// to large smartphones and tablets.
class GatherAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final bool? showNotifications;
  final List<Widget>? actions;
  final double viewportWidth;

  const GatherAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showNotifications,
    this.actions,
    this.viewportWidth = 390,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(GatherTopBarMetrics.forWidth(viewportWidth).toolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = MediaQuery.maybeSizeOf(context)?.width ?? viewportWidth;
    final metrics = GatherTopBarMetrics.forWidth(effectiveWidth);
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    final bool isNotificationsRoute =
        route?.settings.name == '/notifications' || title == 'Notifications';
    final bool shouldShowNotifications =
        showNotifications ?? !isNotificationsRoute;
    final bool canPop = route?.canPop ?? false;
    final bool hasDrawer = Scaffold.maybeOf(context)?.hasDrawer ?? false;
    final bool showLeading = canPop || hasDrawer;
    final bool showBrandEmblem = title == 'Enter Data';
    final String? resolvedSubtitle = subtitle ?? _routeSubtitles[title];

    Widget? leadingWidget;
    if (canPop) {
      leadingWidget = Padding(
        padding: EdgeInsets.only(left: metrics.horizontalPadding),
        child: Align(
          alignment: Alignment.centerLeft,
          child: GatherTopBarButton(
            icon: Icons.arrow_back_ios_new_rounded,
            size: metrics.buttonSize,
            borderRadius: metrics.buttonRadius,
            iconSize: metrics.iconSize - 3,
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      );
    } else if (hasDrawer) {
      leadingWidget = Padding(
        padding: EdgeInsets.only(left: metrics.horizontalPadding),
        child: Align(
          alignment: Alignment.centerLeft,
          child: GatherTopBarButton(
            icon: Icons.menu,
            size: metrics.buttonSize,
            borderRadius: metrics.buttonRadius,
            iconSize: metrics.iconSize,
            tooltip: 'Open navigation menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      );
    }

    final List<Widget> resolvedActions = actions ??
        [
          if (shouldShowNotifications)
            Padding(
              padding: EdgeInsets.only(right: metrics.horizontalPadding),
              child: Center(
                child: badges.Badge(
                  badgeContent: const Text(
                    '1',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  showBadge: false,
                  badgeStyle: const badges.BadgeStyle(
                    shape: badges.BadgeShape.circle,
                    badgeColor: GatherTheme.warning,
                    elevation: 2,
                    padding: EdgeInsets.all(6),
                  ),
                  position: badges.BadgePosition.topEnd(top: 4, end: 4),
                  badgeAnimation: const badges.BadgeAnimation.scale(),
                  child: GatherTopBarButton(
                    icon: Icons.notifications,
                    size: metrics.buttonSize,
                    borderRadius: metrics.buttonRadius,
                    iconSize: metrics.iconSize,
                    tooltip: 'Notifications',
                    backgroundColor: GatherTheme.primarySoft,
                    borderColor: const Color(0xFFDBEAFE),
                    iconColor: GatherTheme.primaryDark,
                    showAccentDot: true,
                    onPressed: () {
                      Navigator.pushNamed(context, '/notifications');
                    },
                  ),
                ),
              ),
            ),
        ];

    return AppBar(
      backgroundColor: const Color(0xFFFFFFFF),
      surfaceTintColor: Colors.transparent,
      foregroundColor: GatherTheme.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: metrics.toolbarHeight,
      centerTitle: false,
      automaticallyImplyLeading: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      leadingWidth:
          showLeading ? metrics.horizontalPadding + metrics.buttonSize : null,
      leading: leadingWidget,
      titleSpacing: showLeading ? metrics.titleGap : metrics.horizontalPadding,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFF5FAFF),
            ],
          ),
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showBrandEmblem) ...[
            GatherLogoBadge(
              size: metrics.logoSize,
              padding: metrics.logoPadding,
              borderRadius: metrics.logoRadius,
              elevated: false,
            ),
            SizedBox(width: metrics.titleGap),
          ],
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: GatherTheme.textPrimary,
                    fontSize: metrics.titleSize,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                    height: 1.15,
                  ),
                ),
                if (resolvedSubtitle != null &&
                    resolvedSubtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    resolvedSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: GatherTheme.textSecondary,
                      fontSize: metrics.subtitleSize,
                      fontWeight: FontWeight.w500,
                      height: 1.15,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      actions: resolvedActions,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(
          height: 1,
          thickness: 1,
          color: GatherTheme.border,
        ),
      ),
    );
  }
}

PreferredSizeWidget appBarWidget(
  BuildContext context,
  String title, {
  String? subtitle,
  bool? showNotifications,
  List<Widget>? actions,
}) {
  final width = MediaQuery.maybeSizeOf(context)?.width ?? 390;
  return GatherAppBar(
    title: title,
    subtitle: subtitle,
    showNotifications: showNotifications,
    actions: actions,
    viewportWidth: width,
  );
}
