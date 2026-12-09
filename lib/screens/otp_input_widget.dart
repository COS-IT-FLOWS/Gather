import 'package:flutter/material.dart';
import 'package:gather/components/appbar_widget.dart';
import 'package:gather/providers/auth_provider.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:provider/provider.dart';

class OtpInputWidget extends StatefulWidget {
  @override
  State<OtpInputWidget> createState() => _OtpInputWidgetState();
}

class _OtpInputWidgetState extends State<OtpInputWidget> {
  final _otpControllers =
      List<TextEditingController>.generate(6, (_) => TextEditingController());
  final _focusNodes = List<FocusNode>.generate(6, (_) => FocusNode());
  bool _isVerifying = false;

  @override
  void dispose() {
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _moveFocus(int index, bool forward) {
    if (forward && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (!forward && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _updateOtpValue() async {
    final otp = _otpControllers.map((c) => c.text).join();
    if (otp.length != 6 || _isVerifying) return;

    setState(() => _isVerifying = true);
    final authProvider = Provider.of<SignInProvider>(context, listen: false);
    await authProvider.verifyOtp(otp);
    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (authProvider.isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/home');
    } else if (authProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage!),
          backgroundColor: GatherTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final phoneNumber = context.select<SignInProvider, String>(
      (p) => p.phoneNumber,
    );

    return Scaffold(
      backgroundColor: GatherTheme.background,
      appBar: appBarWidget(context, 'Enter OTP', showNotifications: false),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: GatherTheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: GatherTheme.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: GatherTheme.primarySoft,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.sms_outlined,
                        color: GatherTheme.primary,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Verify Your Phone',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: GatherTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      phoneNumber.isNotEmpty
                          ? 'Enter the 6-digit code sent to $phoneNumber'
                          : 'Enter the 6-digit verification code sent via SMS',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: GatherTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List<Widget>.generate(6, (index) {
                        return SizedBox(
                          width: 46,
                          child: TextFormField(
                            controller: _otpControllers[index],
                            focusNode: _focusNodes[index],
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: GatherTheme.textPrimary,
                            ),
                            onChanged: (value) {
                              if (value.length == 1) {
                                _moveFocus(index, true);
                              } else if (value.isEmpty) {
                                _moveFocus(index, false);
                              }
                              _updateOtpValue();
                            },
                            keyboardType: TextInputType.number,
                            textInputAction: index < 5
                                ? TextInputAction.next
                                : TextInputAction.done,
                            decoration: InputDecoration(
                              counterText: '',
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              filled: true,
                              fillColor: GatherTheme.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: GatherTheme.border),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                    GatherPrimaryButton(
                      text: 'Verify Code',
                      isLoading: _isVerifying,
                      onPressed: _updateOtpValue,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
