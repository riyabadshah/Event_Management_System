import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/data/services/auth_service.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/validators.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/app_text_fields.dart';
import 'package:frontend/ui/core/widgets/brand_logo.dart';
import 'package:frontend/ui/features/auth/views/organizer_signup_screen.dart';
import 'package:frontend/ui/features/organizer/views/organizer_shell_screen.dart';

/// Organizer / Customer Login screen with field-level validation and demo auth.
class OrganizerLoginScreen extends StatefulWidget {
  const OrganizerLoginScreen({super.key});

  @override
  State<OrganizerLoginScreen> createState() => _OrganizerLoginScreenState();
}

class _OrganizerLoginScreenState extends State<OrganizerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _hasAttemptedSubmit = false;
  bool _initializedFromScope = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromScope) {
      final authVm = EventFlexScope.of(context).authViewModel;
      final remembered = authVm.rememberedIdentifier;
      if (remembered != null && remembered.isNotEmpty) {
        _identifierController.text = remembered;
      }
      _initializedFromScope = true;
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemoCredentials() {
    _identifierController.text = DemoAuthService.demoEmail;
    _passwordController.text = DemoAuthService.demoPassword;
    EventFlexScope.of(context).authViewModel.clearError();
  }

  Future<void> _submit() async {
    setState(() => _hasAttemptedSubmit = true);
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final scope = EventFlexScope.of(context);
    final ok = await scope.authViewModel.login(
      identifier: _identifierController.text,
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
            'Signed in as ${scope.authViewModel.currentUser?.fullName ?? 'Organizer'} (Demo session)',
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

  Future<void> _showForgotPasswordDialog() async {
    final resetController = TextEditingController(
      text: _identifierController.text.trim(),
    );
    final dialogFormKey = GlobalKey<FormState>();
    var isSending = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: EventFlexTheme.surfaceWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text('Reset Password'),
              content: Form(
                key: dialogFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enter your email address or phone number. In demo mode, this simulates sending a password reset link.',
                      style: TextStyle(
                        color: EventFlexTheme.textSecondary,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: resetController,
                      label: 'Email or phone number',
                      hint: 'you@example.com or +1 512 555 0148',
                      prefixIcon: Icons.mark_email_read_outlined,
                      validator: AppValidators.emailOrPhone,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSending
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: EventFlexTheme.primaryPurple,
                  ),
                  onPressed: isSending
                      ? null
                      : () async {
                          if (!(dialogFormKey.currentState?.validate() ??
                              false)) {
                            return;
                          }
                          setDialogState(() => isSending = true);
                          final authVm =
                              EventFlexScope.of(this.context).authViewModel;
                          await authVm.sendPasswordReset(resetController.text);
                          if (!dialogContext.mounted) return;
                          Navigator.of(dialogContext).pop();
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Demo reset instructions simulated for ${resetController.text.trim()}.',
                              ),
                              backgroundColor: EventFlexTheme.accentBlue,
                            ),
                          );
                        },
                  child: isSending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Send Reset Link'),
                ),
              ],
            );
          },
        );
      },
    );
    resetController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authVm = EventFlexScope.of(context).authViewModel;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Organizer Sign In'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: authVm,
          builder: (context, _) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const EventFlexBrandLogo(size: 38),
                      const SizedBox(height: 18),
                      Text(
                        'Welcome back, Organizer',
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in to manage your events, service requirements, quotations, and bookings.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      if (authVm.isDemoMode) ...[
                        DemoModeBanner(
                          title: 'Demo Authentication Mode',
                          description:
                              'No backend is connected. Sessions run locally in memory (demo user: ${DemoAuthService.demoEmail} / ${DemoAuthService.demoPassword}).',
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: authVm.isLoading
                                ? null
                                : _fillDemoCredentials,
                            icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
                            label: const Text('Use Demo Account'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: EventFlexTheme.primaryPurple,
                              side: BorderSide(
                                color: EventFlexTheme.primaryPurple
                                    .withValues(alpha: 0.35),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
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
                                controller: _identifierController,
                                label: 'Email address or phone number',
                                hint: 'ananya@eventflex.demo or +1 512 555 0148',
                                prefixIcon: Icons.person_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                enabled: !authVm.isLoading,
                                autofillHints: const [
                                  AutofillHints.username,
                                  AutofillHints.email,
                                ],
                                validator: AppValidators.emailOrPhone,
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                controller: _passwordController,
                                label: 'Password',
                                hint: 'Enter your password',
                                prefixIcon: Icons.lock_outline_rounded,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                enabled: !authVm.isLoading,
                                onFieldSubmitted: (_) => _submit(),
                                validator: (v) => AppValidators.password(
                                  v,
                                  enforceStrength: false,
                                ),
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
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: authVm.isLoading
                                          ? null
                                          : () => authVm.setRememberMe(
                                                !authVm.rememberMe,
                                              ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Checkbox(
                                            value: authVm.rememberMe,
                                            activeColor:
                                                EventFlexTheme.primaryPurple,
                                            onChanged: authVm.isLoading
                                                ? null
                                                : (v) => authVm.setRememberMe(
                                                      v ?? false,
                                                    ),
                                          ),
                                          const Flexible(
                                            child: Text(
                                              'Remember me',
                                              style: TextStyle(
                                                color:
                                                    EventFlexTheme.textSecondary,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: authVm.isLoading
                                        ? null
                                        : _showForgotPasswordDialog,
                                    child: const Text(
                                      'Forgot password?',
                                      style: TextStyle(
                                        color: EventFlexTheme.accentBlue,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              PrimaryButton(
                                label: 'Login',
                                isLoading: authVm.isLoading,
                                onPressed: _submit,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Don't have an account?",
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
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const OrganizerSignupScreen(),
                                      ),
                                    );
                                  },
                            child: const Text(
                              'Create an account',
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
