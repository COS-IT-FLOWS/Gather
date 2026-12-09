import 'package:flutter/material.dart';
import 'package:gather/models/auth_model.dart';
import 'package:gather/providers/auth_provider.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:provider/provider.dart';

export '../models/auth_model.dart';

class AuthenticationWidget extends StatefulWidget {
  const AuthenticationWidget({super.key});

  @override
  State<AuthenticationWidget> createState() => _AuthenticationWidgetState();
}

class _AuthenticationWidgetState extends State<AuthenticationWidget> {
  late AuthenticationModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final _controller = TextEditingController();
  bool _phoneNumberValid = false;
  bool _isSendingOtp = false;
  PhoneNumber _phoneNumber = PhoneNumber(isoCode: 'IN');
  SignInProvider? _signInProvider;

  @override
  void initState() {
    super.initState();
    _model = AuthenticationModel();
    _model.initState(context);
    _signInProvider = Provider.of<SignInProvider>(context, listen: false);
  }

  Future<void> _signInWithPhone() async {
    if (_signInProvider == null) return;
    FocusScope.of(context).unfocus();

    final rawInput = _controller.text.trim();
    final parsedPhone = _phoneNumber.phoneNumber?.trim() ?? '';
    final dialCode = _phoneNumber.dialCode ?? '+91';
    final phoneStr = parsedPhone.isNotEmpty
        ? parsedPhone
        : (rawInput.isEmpty
            ? ''
            : (rawInput.startsWith('+') ? rawInput : '$dialCode$rawInput'));

    if (rawInput.isEmpty || phoneStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your phone number first.'),
          backgroundColor: GatherTheme.warning,
        ),
      );
      return;
    }

    setState(() => _isSendingOtp = true);
    final success = await _signInProvider!.signInWithPhoneNumber(phoneStr);
    if (!mounted) return;
    setState(() => _isSendingOtp = false);

    if (success) {
      Navigator.pushNamed(context, '/otpscreen');
    } else {
      final err = _signInProvider!.errorMessage ??
          'Unable to send OTP. Please check your number and try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: GatherTheme.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
    }
  }

  Future<void> _openEmailAuthSheet() async {
    if (_signInProvider == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _EmailAuthBottomSheet(signInProvider: _signInProvider!);
      },
    );
  }

  Future<void> _signInWithGoogleAuth() async {
    if (_signInProvider == null) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: const SizedBox(
            width: 140,
            height: 140,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                CircularProgressIndicator(color: GatherTheme.primary),
                SizedBox(height: 20),
                Text(
                  'Logging in...',
                  style: TextStyle(
                    color: GatherTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _signInProvider?.cancelPendingOAuth();
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
    try {
      final signedInUserId = await _signInProvider!.signInWithGoogle();
      if (!mounted) return;
      Navigator.of(context).pop();
      if (signedInUserId.isEmpty && !_signInProvider!.isLoggedIn) {
        throw Exception(_signInProvider!.errorMessage ?? 'Invalid Gmail ID');
      }
      Navigator.pushReplacementNamed(context, '/home');
    } on OAuthCancelledException {
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      final errorText = _signInProvider?.errorMessage ?? 'Invalid Gmail ID';
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Error'),
            content: Text(errorText),
            actions: <Widget>[
              ElevatedButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SignInProvider>(
      builder: (context, signInProvider, child) {
        _signInProvider = signInProvider;
        return GestureDetector(
          onTap: () => _model.unfocusNode.canRequestFocus
              ? FocusScope.of(context).requestFocus(_model.unfocusNode)
              : FocusScope.of(context).unfocus(),
          child: Scaffold(
            key: scaffoldKey,
            backgroundColor: const Color(0xFFF1F5F9),
            resizeToAvoidBottomInset: true,
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF8FAFC),
                    Color(0xFFEFF6FF),
                    Color(0xFFE2E8F0),
                  ],
                  stops: [0.0, 0.52, 1.0],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -70,
                    right: -60,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF0B5ED7).withValues(alpha: 0.10),
                            const Color(0xFF0B5ED7).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -90,
                    left: -70,
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF0A2540).withValues(alpha: 0.09),
                            const Color(0xFF0A2540).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 28,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width >= 600
                                ? 480
                                : 440,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Center(
                                child: GatherLogoBadge(
                                  size: 88,
                                  padding: 15,
                                  borderRadius: 24,
                                ),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Sign Up',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: GatherTheme.textPrimary,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Record rainfall, river, groundwater & tidal observations for your community.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: GatherTheme.textSecondary,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 28),
                              Container(
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: GatherTheme.primaryDark
                                          .withValues(alpha: 0.08),
                                      blurRadius: 28,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    GatherPrimaryButton(
                                      text: 'Continue with Google',
                                      backgroundColor: Colors.white,
                                      textColor: GatherTheme.textPrimary,
                                      borderSide: const BorderSide(
                                        color: GatherTheme.border,
                                        width: 1.5,
                                      ),
                                      icon: Container(
                                        width: 22,
                                        height: 22,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDB4437)
                                              .withValues(alpha: 0.12),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Text(
                                          'G',
                                          style: TextStyle(
                                            color: Color(0xFFDB4437),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      onPressed: _signInWithGoogleAuth,
                                    ),
                                    const SizedBox(height: 10),
                                    GatherPrimaryButton(
                                      text: 'Continue with Email',
                                      backgroundColor: GatherTheme.primarySoft,
                                      textColor: GatherTheme.primaryDark,
                                      borderSide: const BorderSide(
                                        color: Color(0xFFBFDBFE),
                                        width: 1.2,
                                      ),
                                      icon: const Icon(
                                        Icons.email_outlined,
                                        size: 20,
                                        color: GatherTheme.primary,
                                      ),
                                      onPressed: _openEmailAuthSheet,
                                    ),
                                    const SizedBox(height: 14),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        const Text(
                                          'Already have an account? ',
                                          style: TextStyle(
                                            color: GatherTheme.textSecondary,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: _openEmailAuthSheet,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: const Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 2,
                                            ),
                                            child: Text(
                                              'Sign In',
                                              style: TextStyle(
                                                color: GatherTheme.primary,
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                              const SizedBox(height: 20),
                              Row(
                                children: const [
                                  Expanded(
                                    child: Divider(color: GatherTheme.border),
                                  ),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      'OR',
                                      style: TextStyle(
                                        color: GatherTheme.textMuted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(color: GatherTheme.border),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              InternationalPhoneNumberInput(
                                onInputChanged: (PhoneNumber number) {
                                  _phoneNumber = number;
                                },
                                onInputValidated: (bool value) {
                                  if (_phoneNumberValid != value) {
                                    setState(() {
                                      _phoneNumberValid = value;
                                    });
                                  }
                                },
                                selectorConfig: const SelectorConfig(
                                  selectorType:
                                      PhoneInputSelectorType.BOTTOM_SHEET,
                                  useEmoji: false,
                                ),
                                ignoreBlank: false,
                                autoValidateMode:
                                    AutovalidateMode.onUserInteraction,
                                initialValue: PhoneNumber(isoCode: 'IN'),
                                textFieldController: _controller,
                                keyboardType: TextInputType.phone,
                                inputDecoration: InputDecoration(
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.never,
                                  labelText: 'Phone Number',
                                  hintText: 'Enter your phone number',
                                  filled: true,
                                  fillColor: GatherTheme.background,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: GatherTheme.border,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: GatherTheme.primary,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: GatherTheme.error,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: GatherTheme.error,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              GatherPrimaryButton(
                                text: 'Sign Up with Phone',
                                isLoading: _isSendingOtp,
                                onPressed: _signInWithPhone,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
      },
    );
  }
}

class _EmailAuthBottomSheet extends StatefulWidget {
  final SignInProvider signInProvider;

  const _EmailAuthBottomSheet({required this.signInProvider});

  @override
  State<_EmailAuthBottomSheet> createState() => _EmailAuthBottomSheetState();
}

class _EmailAuthBottomSheetState extends State<_EmailAuthBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final ok = _isSignUp
        ? await widget.signInProvider.signUpWithEmail(email, password)
        : await widget.signInProvider.signInWithEmail(email, password);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (ok) {
      Navigator.of(context).pop();
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      final msg = widget.signInProvider.errorMessage ??
          'Unable to authenticate with email.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: GatherTheme.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.viewInsetsOf(context),
      child: Container(
        decoration: const BoxDecoration(
          color: GatherTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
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
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  _isSignUp ? 'Create Account with Email' : 'Sign In with Email',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: GatherTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _isSignUp
                      ? 'Register your observer email and password directly.'
                      : 'Sign in directly without browser redirects.',
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: GatherTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty || !v.contains('@')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                  ),
                  validator: (value) {
                    if ((value ?? '').length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                GatherPrimaryButton(
                  text: _isSignUp ? 'Create Account' : 'Sign In',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    setState(() => _isSignUp = !_isSignUp);
                  },
                  child: Text(
                    _isSignUp
                        ? 'Already have an account? Sign In'
                        : 'New observer? Create an email account',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
