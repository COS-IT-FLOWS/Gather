import 'package:flutter/material.dart';
import 'package:gather/components/appbar_widget.dart';
import 'package:gather/components/data_text_form_widget.dart';
import 'package:gather/components/drawer_widget.dart';
import 'package:gather/components/floating_camera_widget.dart';
import 'package:gather/models/list_view_model.dart';
import 'package:gather/models/user_data_model.dart';
import 'package:gather/providers/auth_provider.dart';
import 'package:gather/providers/database_provider.dart';
import 'package:gather/providers/profile_provider.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HomePageWidget extends StatefulWidget {
  const HomePageWidget({super.key});

  @override
  State<HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<HomePageWidget> {
  late HomePageModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  Future<UserDataModel>? _userDataFuture;
  String? _loadedUserId;

  static const List<_ParamCardConfig> _params = [
    _ParamCardConfig(
      paramType: 'RAINFALL',
      title: 'Rainfall',
      unit: 'mm',
      imageAsset: 'assets/images/data_param_rainfall.png',
      accentColor: Color(0xFF0284C7),
      softBg: Color(0xFFE0F2FE),
      prefix: 'CSRF',
    ),
    _ParamCardConfig(
      paramType: 'RIVER',
      title: 'River',
      unit: 'm',
      imageAsset: 'assets/images/data_param_river.png',
      accentColor: Color(0xFF0D9488),
      softBg: Color(0xFFCCFBF1),
      prefix: 'CSRV',
    ),
    _ParamCardConfig(
      paramType: 'GROUNDWATER',
      title: 'Groundwater',
      unit: 'm',
      imageAsset: 'assets/images/data_param_well.png',
      accentColor: Color(0xFF4F46E5),
      softBg: Color(0xFFE0E7FF),
      prefix: 'CSGW',
    ),
    _ParamCardConfig(
      paramType: 'TIDAL',
      title: 'Tidal',
      unit: 'm',
      imageAsset: 'assets/images/data_param_tide.png',
      accentColor: Color(0xFF0369A1),
      softBg: Color(0xFFE0F2FE),
      prefix: 'CSTD',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _model = HomePageModel();
    _model.initState(context);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProvider = context.watch<SignInProvider>();
    final databaseProvider = context.read<DatabaseProvider>();
    if (_userDataFuture == null || _loadedUserId != authProvider.userId) {
      _loadedUserId = authProvider.userId;
      _userDataFuture = databaseProvider.readUserData(authProvider.userId);
    }
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _openEntrySheet(_ParamCardConfig config) async {
    await showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      context: context,
      builder: (context) {
        return GestureDetector(
          onTap: () => _model.unfocusNode.canRequestFocus
              ? FocusScope.of(context).requestFocus(_model.unfocusNode)
              : FocusScope.of(context).unfocus(),
          child: Padding(
            padding: MediaQuery.viewInsetsOf(context),
            child: DataTextFormWidget(
              paramType: config.paramType,
              unitType: config.unit,
            ),
          ),
        );
      },
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<SignInProvider>();
    final databaseProvider = context.read<DatabaseProvider>();
    if (_userDataFuture == null || _loadedUserId != authProvider.userId) {
      _loadedUserId = authProvider.userId;
      _userDataFuture = databaseProvider.readUserData(authProvider.userId);
    }
    final profileProvider = context.read<ProfileProvider>();
    final recentObservations =
        context.watch<DatabaseProvider>().recentObservations;

    return FutureBuilder<UserDataModel>(
      future: _userDataFuture,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final UserDataModel userData = snapshot.data!;
          if (_loadedUserId == authProvider.userId &&
              authProvider.userId.isNotEmpty &&
              userData.stationIds != null) {
            profileProvider.setStationIds(userData.stationIds!);
          }
          final stationIds = profileProvider.stationIds ?? [];
          final displayName = [
            userData.firstName?.trim() ?? '',
            userData.lastName?.trim() ?? '',
          ].where((s) => s.isNotEmpty).join(' ');

          return GestureDetector(
            onTap: () => _model.unfocusNode.canRequestFocus
                ? FocusScope.of(context).requestFocus(_model.unfocusNode)
                : FocusScope.of(context).unfocus(),
            child: Scaffold(
              key: scaffoldKey,
              backgroundColor: GatherTheme.background,
              appBar: appBarWidget(context, 'Enter Data'),
              drawer: const DrawerWidget(),
              body: SafeArea(
                child: RefreshIndicator(
                  onRefresh: () async {
                    final authProvider = context.read<SignInProvider>();
                    final databaseProvider = context.read<DatabaseProvider>();
                    setState(() {
                      _userDataFuture =
                          databaseProvider.readUserData(authProvider.userId);
                    });
                    await _userDataFuture;
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 96),
                    child: GatherResponsiveContainer(
                      maxWidth: 920,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                GatherTheme.primaryDark,
                                GatherTheme.primary,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    GatherTheme.primary.withValues(alpha: 0.18),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.cloud_done_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          displayName.isNotEmpty
                                              ? 'Welcome, $displayName'
                                              : 'Community Observer',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          DateFormat('EEEE, MMM d, y')
                                              .format(DateTime.now()),
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.8),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              if (stationIds.isNotEmpty)
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: stationIds
                                      .map(
                                        (id) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.16),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            id.toString(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                )
                              else
                                Text(
                                  'No station IDs assigned yet. Check your Profile or contact EQUINOCT.',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 12.5,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Weather Parameters',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: GatherTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Select a category below to record an observation.',
                          style: TextStyle(
                            fontSize: 13,
                            color: GatherTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        LayoutBuilder(
                          builder: (context, gridConstraints) {
                            final availableWidth = gridConstraints.maxWidth;
                            final int crossAxisCount =
                                availableWidth >= 680 ? 4 : 2;
                            final double spacing = availableWidth < 330 ? 10 : 12;
                            final double aspectRatio;
                            if (availableWidth >= 680) {
                              aspectRatio = 0.96;
                            } else if (availableWidth >= 460) {
                              aspectRatio = 1.42;
                            } else if (availableWidth < 330) {
                              aspectRatio = 0.84;
                            } else {
                              aspectRatio = 0.96;
                            }

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _params.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisSpacing: spacing,
                                crossAxisSpacing: spacing,
                                childAspectRatio: aspectRatio,
                              ),
                              itemBuilder: (context, index) {
                                final config = _params[index];
                                final matchedStation = stationIds
                                    .map((e) => e.toString())
                                    .firstWhere(
                                      (id) =>
                                          id.contains(config.prefix) ||
                                          id.contains('TEST'),
                                      orElse: () => '',
                                    );
                                return _ParameterCard(
                                  config: config,
                                  assignedStation: matchedStation,
                                  onTap: () => _openEntrySheet(config),
                                );
                              },
                            );
                          },
                        ),
                        if (recentObservations.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          const Text(
                            'Recent Submissions',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: GatherTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...recentObservations.take(5).map(
                                (item) => Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: GatherTheme.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border:
                                        Border.all(color: GatherTheme.border),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: GatherTheme.primarySoft,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Icon(
                                          Icons.check_circle_outline_rounded,
                                          color: GatherTheme.primary,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${item.paramType} \u2022 ${item.stationId}',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: GatherTheme.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              DateFormat('MMM d, hh:mm a')
                                                  .format(item.timestamp),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color:
                                                    GatherTheme.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '${item.value} ${item.unit}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: GatherTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ],
                      ],
                    ),
                    ),
                  ),
                ),
              ),
              floatingActionButton: FloatingCameraWidget(),
            ),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            appBar: appBarWidget(context, 'Enter Data'),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Error: ${snapshot.error}'),
              ),
            ),
          );
        } else {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: GatherTheme.primary),
            ),
          );
        }
      },
    );
  }
}

class _ParamCardConfig {
  final String paramType;
  final String title;
  final String unit;
  final String imageAsset;
  final Color accentColor;
  final Color softBg;
  final String prefix;

  const _ParamCardConfig({
    required this.paramType,
    required this.title,
    required this.unit,
    required this.imageAsset,
    required this.accentColor,
    required this.softBg,
    required this.prefix,
  });
}

class _ParameterCard extends StatelessWidget {
  final _ParamCardConfig config;
  final String assignedStation;
  final VoidCallback onTap;

  const _ParameterCard({
    required this.config,
    required this.assignedStation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GatherTheme.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              width: 1.5,
              color: config.accentColor.withValues(alpha: 0.25),
            ),
            boxShadow: [
              BoxShadow(
                color: config.accentColor.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: config.softBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Image.asset(
                  config.imageAsset,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                config.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: GatherTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: assignedStation.isNotEmpty
                      ? config.softBg
                      : GatherTheme.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  assignedStation.isNotEmpty
                      ? '$assignedStation (${config.unit})'
                      : 'Unit: ${config.unit}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: assignedStation.isNotEmpty
                        ? config.accentColor
                        : GatherTheme.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
