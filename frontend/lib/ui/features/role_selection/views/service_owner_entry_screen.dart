import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:http/http.dart' as http;

class ServiceOwnerEntryScreen extends StatefulWidget {
  const ServiceOwnerEntryScreen({super.key});

  @override
  State<ServiceOwnerEntryScreen> createState() =>
      _ServiceOwnerEntryScreenState();
}

class _ServiceOwnerEntryScreenState extends State<ServiceOwnerEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignup = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _error;

  // Keep this URL aligned with your running backend.
  static const String _baseUrl = 'https://event-management-system-xyrw.onrender.com';
  

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final endpoint = _isSignup ? '/auth/register' : '/auth/login';

      final body = <String, dynamic>{
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
      };

      if (_isSignup) {
        body['name'] = _nameController.text.trim();
        body['role'] = 'service_owner';
      }

      final response = await http
          .post(
            Uri.parse('$_baseUrl$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        String message = 'Request failed (${response.statusCode}).';

        if (decoded is Map && decoded['detail'] != null) {
          message = decoded['detail'].toString();
        }

        throw Exception(message);
      }

      if (decoded is! Map || decoded['user'] is! Map) {
        throw Exception('Unexpected response from server.');
      }

      final user = Map<String, dynamic>.from(decoded['user'] as Map);
      final role = user['role']?.toString();

      if (role != 'service_owner') {
        throw Exception(
          'This account is not a Service Owner account. '
          'Please use the correct account.',
        );
      }

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => _ServiceOwnerDashboard(
            name: (user['name'] ?? 'Service Owner').toString(),
            email: (user['email'] ?? '').toString(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Service Owner Portal')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: EventFlexTheme.accentBlueLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.storefront_rounded,
                            size: 52,
                            color: EventFlexTheme.accentBlue,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'EventFlex Business',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Manage quotations, bookings and your team.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _isSignup ? 'Create your account' : 'Welcome back',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isSignup
                          ? 'Register as a Service Owner.'
                          : 'Sign in to your Service Owner account.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    if (_isSignup) ...[
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Business owner name',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (!RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(email)) {
                          return 'Enter a valid email address.';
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
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter your password.';
                        }
                        if (_isSignup && value.length < 8) {
                          return 'Use at least 8 characters.';
                        }
                        return null;
                      },
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _isLoading ? null : _submit,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              _isSignup
                                  ? Icons.person_add_alt_1
                                  : Icons.login,
                            ),
                      label: Text(
                        _isLoading
                            ? 'Please wait...'
                            : _isSignup
                                ? 'Create Service Owner Account'
                                : 'Sign In',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              setState(() {
                                _isSignup = !_isSignup;
                                _error = null;
                              });
                            },
                      child: Text(
                        _isSignup
                            ? 'Already registered? Sign in'
                            : 'New Service Owner? Create an account',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Staff members are managed by their Service Owner '
                      'and do not need separate app accounts.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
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

class _ServiceOwnerDashboard extends StatelessWidget {
  const _ServiceOwnerDashboard({
    required this.name,
    required this.email,
  });

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Business Dashboard')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  size: 64,
                  color: EventFlexTheme.accentBlue,
                ),
                const SizedBox(height: 16),
                Text(
                  'Welcome, $name!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(email, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.request_quote_outlined),
                    title: Text('Quotations'),
                    subtitle: Text(
                      'Connect this section to the quotations API next.',
                    ),
                  ),
                ),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.event_available_outlined),
                    title: Text('Bookings'),
                    subtitle: Text(
                      'Connect this section to your bookings API next.',
                    ),
                  ),
                ),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.groups_outlined),
                    title: Text('Manage your team'),
                    subtitle: Text(
                      'Team management integration is still pending.',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Back to role selection'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}