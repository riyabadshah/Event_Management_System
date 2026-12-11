import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/validators.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/app_text_fields.dart';
import 'package:frontend/ui/features/organizer/views/organizer_shell_screen.dart';

/// Organizer / Customer Signup screen with full validation and demo mode disclosure.
class OrganizerSignupScreen extends StatefulWidget {
  const OrganizerSignupScreen({super.key});

  @override
  State<OrganizerSignupScreen> createState() => _OrganizerSignupScreenState();
}

class _OrganizerSignupScreenState extends State<OrganizerSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _hasAttemptedSubmit = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _hasAttemptedSubmit = true;
      _showTermsError = !_acceptedTerms;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || !_acceptedTerms) return;

    final scope = EventFlexScope.of(context);
    final ok = await scope.authViewModel.signup(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (ok) {
      final organizerId = scope.authViewModel.currentUser?.id ?? 'org-demo-1';
      await scope.organizerViewModel.initialize(organizerId: organizerId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Demo account ready for ${scope.authViewModel.currentUser?.firstName ?? 'Organizer'}!',
          ),
          backgroundColor: EventFlexTheme.successGreen,
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const OrganizerShellScreen(),
        ),
        (route) => false,
      );
    }
  }

  void _showTermsDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EventFlexTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('EventFlex Terms & Privacy'),
        content: const SingleChildScrollView(
          child: Text(
            'EventFlex connects Event Organizers with verified Service Owners.\n\n'
            '1. Organizers create events, request quotations, and confirm bookings directly with Service Owners.\n'
            '2. Service Owners manage their own internal staff and service delivery.\n'
            '3. Demo Notice: When no backend is attached, profile data is stored strictly in memory for the active session.',
            style: TextStyle(
              color: EventFlexTheme.textSecondary,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EventFlexTheme.primaryPurple,
            ),
            onPressed: () {
              setState(() {
                _acceptedTerms = true;
                _showTermsError = false;
              });
              Navigator.of(ctx).pop();
            },
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVm = EventFlexScope.of(context).authViewModel;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Organizer Account'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: authVm,
          builder: (context, _) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start planning with EventFlex',
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Create an Event Organizer account to post events, receive quotations, and track your bookings.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      if (authVm.isDemoMode) ...[
                        const DemoModeBanner(
                          title: 'Local Demo Registration',
                          description:
                              'No backend server is connected yet. Demo accounts are kept in local session memory only and are not persisted or securely stored.',
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (authVm.errorMessage != null) ...[
                        ErrorBanner(
                          message: authVm.errorMessage!,
                          onDismiss: authVm.clearError,
                        ),
                        const SizedBox(height: 14),
                      ],
                      SurfaceCard(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: _hasAttemptedSubmit
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppTextField(
                                controller: _nameController,
                                label: 'Full name',
                                hint: 'e.g. Ananya Sharma',
                                prefixIcon: Icons.badge_outlined,
                                textInputAction: TextInputAction.next,
                                enabled: !authVm.isLoading,
                                validator: AppValidators.fullName,
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                controller: _emailController,
                                label: 'Email address',
                                hint: 'name@example.com',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                enabled: !authVm.isLoading,
                                validator: AppValidators.email,
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                controller: _phoneController,
                                label: 'Phone number',
                                hint: '+1 512 555 0148',
                                prefixIcon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                enabled: !authVm.isLoading,
                                validator: AppValidators.phone,
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                controller: _passwordController,
                                label: 'Password',
                                hint: 'Min 6 chars with at least 1 number',
                                prefixIcon: Icons.lock_outline_rounded,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.next,
                                enabled: !authVm.isLoading,
                                validator: AppValidators.password,
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: EventFlexTheme.textMuted,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                controller: _confirmPasswordController,
                                label: 'Confirm password',
                                hint: 'Re-enter your password',
                                prefixIcon: Icons.lock_reset_rounded,
                                obscureText: _obscureConfirmPassword,
                                textInputAction: TextInputAction.done,
                                enabled: !authVm.isLoading,
                                onFieldSubmitted: (_) => _submit(),
                                validator: (v) => AppValidators.confirmPassword(
                                  v,
                                  _passwordController.text,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirmPassword =
                                          !_obscureConfirmPassword;
                                    });
                                  },
                                  tooltip: _obscureConfirmPassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  icon: Icon(
                                    _obscureConfirmPassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: EventFlexTheme.textMuted,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Checkbox(
                                    value: _acceptedTerms,
                                    activeColor: EventFlexTheme.primaryPurple,
                                    onChanged: authVm.isLoading
                                        ? null
                                        : (v) {
                                            setState(() {
                                              _acceptedTerms = v ?? false;
                                              if (_acceptedTerms) {
                                                _showTermsError = false;
                                              }
                                            });
                                          },
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          const Text(
                                            'I accept the ',
                                            style: TextStyle(
                                              color:
                                                  EventFlexTheme.textSecondary,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: _showTermsDialog,
                                            child: const Text(
                                              'Terms and Conditions',
                                              style: TextStyle(
                                                color:
                                                    EventFlexTheme.accentBlue,
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                                decoration:
                                                    TextDecoration.underline,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_showTermsError)
                                const Padding(
                                  padding: EdgeInsets.only(left: 12, bottom: 8),
                                  child: Text(
                                    'Please accept the Terms and Conditions to continue.',
                                    style: TextStyle(
                                      color: EventFlexTheme.errorRed,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 14),
                              PrimaryButton(
                                label: 'Create Account',
                                isLoading: authVm.isLoading,
                                onPressed: _submit,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Already have an account?',
                            style: TextStyle(
                              color: EventFlexTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          TextButton(
                            onPressed: authVm.isLoading
                                ? null
                                : () {
                                    authVm.clearError();
                                    Navigator.of(context).pop();
                                  },
                            child: const Text(
                              'Sign in',
                              style: TextStyle(
                                color: EventFlexTheme.primaryPurple,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
