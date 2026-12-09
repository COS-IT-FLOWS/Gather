import 'package:flutter/material.dart';
import 'package:gather/components/appbar_widget.dart';
import 'package:gather/models/user_data_model.dart';
import 'package:gather/providers/auth_provider.dart';
import 'package:gather/providers/database_provider.dart';
import 'package:gather/providers/profile_provider.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:provider/provider.dart';

class ProfileWidget extends StatefulWidget {
  @override
  State<ProfileWidget> createState() => _ProfileWidgetState();
}

class _ProfileWidgetState extends State<ProfileWidget> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _userAgeController = TextEditingController();

  late Future<UserDataModel> _profileFuture;
  bool _controllersPopulated = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final databaseProvider = context.read<DatabaseProvider>();
    final authProvider = context.read<SignInProvider>();
    _profileFuture = databaseProvider.readUserData(authProvider.userId);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneNumberController.dispose();
    _emailController.dispose();
    _occupationController.dispose();
    _userAgeController.dispose();
    super.dispose();
  }

  Future<void> _toggleEditOrSave(
    ProfileProvider profileProvider,
    DatabaseProvider databaseProvider,
  ) async {
    if (!profileProvider.isEditProfileDetails) {
      profileProvider.setProfileEditFlag(true);
      return;
    }

    setState(() => _isSaving = true);
    final userDataWriteModel = UserDataModel(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phoneNumber: _phoneNumberController.text.trim(),
      emailAddress: _emailController.text.trim(),
      occupation: _occupationController.text.trim(),
      userAge: int.tryParse(_userAgeController.text.trim()) ?? 0,
    );
    final saved = await databaseProvider.insertUserData(userDataWriteModel);
    if (!mounted) return;
    setState(() => _isSaving = false);
    profileProvider.setProfileEditFlag(false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Profile updated successfully.'
              : (databaseProvider.lastError ?? 'Unable to update profile.'),
        ),
        backgroundColor: saved ? GatherTheme.success : GatherTheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final databaseProvider = context.read<DatabaseProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final isEditing = profileProvider.isEditProfileDetails;
    final topBarMetrics = GatherTopBarMetrics.forContext(context);

    return Scaffold(
      backgroundColor: GatherTheme.background,
      appBar: appBarWidget(
        context,
        'User Profile',
        actions: [
          if (_isSaving)
            Padding(
              padding: EdgeInsets.only(right: topBarMetrics.horizontalPadding),
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: GatherTheme.primary,
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.only(right: topBarMetrics.horizontalPadding),
              child: Center(
                child: GatherTopBarButton(
                  icon: !isEditing ? Icons.edit : Icons.check,
                  size: topBarMetrics.buttonSize,
                  borderRadius: topBarMetrics.buttonRadius,
                  iconSize: topBarMetrics.iconSize - 1,
                  tooltip: isEditing ? 'Save Profile' : 'Edit Profile',
                  backgroundColor: GatherTheme.primarySoft,
                  borderColor: const Color(0xFFDBEAFE),
                  iconColor: GatherTheme.primaryDark,
                  onPressed: () =>
                      _toggleEditOrSave(profileProvider, databaseProvider),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<UserDataModel>(
          future: _profileFuture,
          builder: (BuildContext context, AsyncSnapshot<UserDataModel> snapshot) {
            if (snapshot.hasData) {
              final UserDataModel userData = snapshot.data!;
              if (!_controllersPopulated) {
                _firstNameController.text = userData.firstName ?? '';
                _lastNameController.text = userData.lastName ?? '';
                _phoneNumberController.text = userData.phoneNumber ?? '';
                _emailController.text = userData.emailAddress ?? '';
                _occupationController.text = userData.occupation ?? '';
                _userAgeController.text = (userData.userAge ?? 0).toString();
                _controllersPopulated = true;
              }

              final fullName = [
                _firstNameController.text.trim(),
                _lastNameController.text.trim(),
              ].where((s) => s.isNotEmpty).join(' ');

              return SingleChildScrollView(
                child: GatherResponsiveContainer(
                  maxWidth: 720,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: GatherTheme.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: GatherTheme.border),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: GatherTheme.primarySoft,
                            child: Text(
                              fullName.isNotEmpty
                                  ? fullName[0].toUpperCase()
                                  : 'G',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: GatherTheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fullName.isNotEmpty
                                      ? fullName
                                      : 'Gather Member',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: GatherTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _emailController.text.isNotEmpty
                                      ? _emailController.text
                                      : (_phoneNumberController.text.isNotEmpty
                                          ? _phoneNumberController.text
                                          : 'Community Weather Observer'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: GatherTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: GatherTheme.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: GatherTheme.border),
                      ),
                      child: Column(
                        children: [
                          _ProfileField(
                            label: 'First Name',
                            controller: _firstNameController,
                            readOnly: !isEditing,
                            icon: Icons.person_outline,
                          ),
                          const SizedBox(height: 12),
                          _ProfileField(
                            label: 'Last Name',
                            controller: _lastNameController,
                            readOnly: !isEditing,
                            icon: Icons.badge_outlined,
                          ),
                          const SizedBox(height: 12),
                          _ProfileField(
                            label: 'Phone',
                            controller: _phoneNumberController,
                            readOnly: !isEditing,
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            readOnly: true,
                            controller: _emailController,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _ProfileField(
                            label: 'Occupation',
                            controller: _occupationController,
                            readOnly: !isEditing,
                            icon: Icons.work_outline,
                          ),
                          const SizedBox(height: 12),
                          _ProfileField(
                            label: 'Age',
                            controller: _userAgeController,
                            readOnly: !isEditing,
                            icon: Icons.cake_outlined,
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: GatherTheme.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: GatherTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Station IDs:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: GatherTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (userData.stationIds != null &&
                              userData.stationIds!.isNotEmpty)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: userData.stationIds!
                                  .map(
                                    (id) => Chip(
                                      backgroundColor: GatherTheme.primarySoft,
                                      side: BorderSide.none,
                                      label: Text(
                                        id.toString(),
                                        style: const TextStyle(
                                          color: GatherTheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            )
                          else
                            const Text(
                              'None',
                              style: TextStyle(
                                color: GatherTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                ),
              );
            } else if (snapshot.hasError) {
              return const Center(child: Text('Data unavailable'));
            } else {
              return const Center(
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(color: GatherTheme.primary),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool readOnly;
  final IconData icon;
  final TextInputType? keyboardType;

  const _ProfileField({
    required this.label,
    required this.controller,
    required this.readOnly,
    required this.icon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      readOnly: readOnly,
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        fontSize: 15,
        color: readOnly ? GatherTheme.textSecondary : GatherTheme.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        fillColor: readOnly ? GatherTheme.background : Colors.white,
      ),
    );
  }
}
