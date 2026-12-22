

import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/app_text_fields.dart';
import 'package:frontend/ui/features/organizer/views/organizer_shell_screen.dart';

class EmailOtpScreen extends StatefulWidget {
  const EmailOtpScreen({
    super.key,
    required this.email,
  });

  final String email;

  @override
  State<EmailOtpScreen> createState() => _EmailOtpScreenState();
}

class _EmailOtpScreenState extends State<EmailOtpScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final scope = EventFlexScope.of(context);
    final authVm = scope.authViewModel;

    final success = await authVm.verifyEmailOtp(
      email: widget.email,
      otp: _otpController.text.trim(),
    );

    if (!mounted) return;

    if (!success) return;

    final userId = authVm.currentUser?.id;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account verified, but user details are unavailable.'),
        ),
      );
      return;
    }

    await scope.organizerViewModel.initialize(
      organizerId: userId,
    );

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const OrganizerShellScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVm = EventFlexScope.of(context).authViewModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Email'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: authVm,
          builder: (context, _) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: SurfaceCard(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(
                            Icons.mark_email_read_outlined,
                            size: 64,
                            color: EventFlexTheme.primaryPurple,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Check your email',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Enter the 6-digit verification code sent to:',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.email,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (authVm.errorMessage != null) ...[
                            ErrorBanner(
                              message: authVm.errorMessage!,
                              onDismiss: authVm.clearError,
                            ),
                            const SizedBox(height: 16),
                          ],
                          AppTextField(
                            controller: _otpController,
                            label: 'Verification code',
                            hint: 'Enter 6-digit OTP',
                            prefixIcon: Icons.lock_outline,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            enabled: !authVm.isLoading,
                            validator: (value) {
                              final otp = value?.trim() ?? '';

                              if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
                                return 'Enter a valid 6-digit OTP.';
                              }

                              return null;
                            },
                            onFieldSubmitted: (_) => _verifyOtp(),
                          ),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: 'Verify Email',
                            isLoading: authVm.isLoading,
                            onPressed: _verifyOtp,
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: authVm.isLoading
                                ? null
                                : () => Navigator.of(context).pop(),
                            child: const Text('Back to Sign Up'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
