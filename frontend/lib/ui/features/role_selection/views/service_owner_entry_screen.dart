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
  final Set<String> _selectedCategories = {};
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

    if (_isSignup && _selectedCategories.isEmpty) {
      setState(() => _error = 'Select at least one service category.');
      return;
    }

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
        body['categories'] = _selectedCategories.toList();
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

      if (_isSignup) {
        if (decoded is! Map) {
          throw Exception('Unexpected signup response from server.');
        }

        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => _ServiceOwnerOtpScreen(
              email: _emailController.text.trim(),
            ),
          ),
        );
        return;
      }

      if (decoded is! Map || decoded['user'] is! Map) {
        throw Exception('Unexpected response from server.');
      }

      final user = Map<String, dynamic>.from(decoded['user'] as Map);
      final token = decoded['access_token']?.toString() ?? '';
      if (token.isEmpty) {
        throw Exception('Login succeeded but no access token was returned.');
      }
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
            token: token,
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
                    if (_isSignup) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Services you provide',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Select all categories your business handles.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Decoration'),
                        value: _selectedCategories.contains('Decoration'),
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              _selectedCategories.add('Decoration');
                            } else {
                              _selectedCategories.remove('Decoration');
                            }
                            _error = null;
                          });
                        },
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Catering'),
                        value: _selectedCategories.contains('Catering'),
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              _selectedCategories.add('Catering');
                            } else {
                              _selectedCategories.remove('Catering');
                            }
                            _error = null;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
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

class _ServiceOwnerDashboard extends StatefulWidget {
  const _ServiceOwnerDashboard({
    required this.name,
    required this.email,
    required this.token,
  });

  final String name;
  final String email;
  final String token;

  @override
  State<_ServiceOwnerDashboard> createState() =>
      _ServiceOwnerDashboardState();
}

class _ServiceOwnerDashboardState extends State<_ServiceOwnerDashboard> {
  static const String _baseUrl =
      'https://event-management-system-xyrw.onrender.com';

  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _requirements = [];

  @override
  void initState() {
    super.initState();
    _loadRequirements();
  }

  Future<void> _loadRequirements() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/requirements'),
            headers: {
              'Authorization': 'Bearer ${widget.token}',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 20));

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        var message = 'Could not load requirements (${response.statusCode}).';
        if (decoded is Map && decoded['detail'] != null) {
          message = decoded['detail'].toString();
        }
        throw Exception(message);
      }

      if (decoded is! List) {
        throw Exception('Unexpected requirements response from server.');
      }

      final requirements = decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;
      setState(() {
        _requirements = requirements;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  String _money(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? '') ?? 0;
    return '?${amount.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh requirements',
            onPressed: _isLoading ? null : _loadRequirements,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadRequirements,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Icon(
                      Icons.storefront_rounded,
                      size: 48,
                      color: EventFlexTheme.accentBlue,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Welcome, ${widget.name}!',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(widget.email, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Matching service requirements',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 36),
                      const SizedBox(height: 8),
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _loadRequirements,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_requirements.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(Icons.event_busy_outlined, size: 40),
                      SizedBox(height: 10),
                      Text(
                        'No matching requirements are available right now.',
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'New requests matching your selected services will '
                        'appear here when available.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._requirements.map((item) {
                final category =
                    (item['category'] ?? 'Service').toString();
                final quantity = item['quantity']?.toString() ?? '1';
                final budget = _money(item['budget']);
                final instructions =
                    (item['instructions'] ?? '').toString().trim();
                final status = (item['status'] ?? 'open').toString();

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.event_available_outlined,
                              color: EventFlexTheme.accentBlue,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                category,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Chip(label: Text(status)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('Quantity: $quantity'),
                        const SizedBox(height: 4),
                        Text('Budget: $budget'),
                        if (instructions.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Instructions: $instructions'),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.logout),
              label: const Text('Back to role selection'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceOwnerOtpScreen extends StatefulWidget {
  const _ServiceOwnerOtpScreen({required this.email});

  final String email;

  @override
  State<_ServiceOwnerOtpScreen> createState() =>
      _ServiceOwnerOtpScreenState();
}

class _ServiceOwnerOtpScreenState extends State<_ServiceOwnerOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  static const String _baseUrl =
      'https://event-management-system-xyrw.onrender.com';

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/auth/verify-otp'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': widget.email,
              'otp': _otpController.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 20));

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        var message = 'OTP verification failed (${response.statusCode}).';
        if (decoded is Map && decoded['detail'] != null) {
          message = decoded['detail'].toString();
        }
        throw Exception(message);
      }

      if (decoded is! Map || decoded['user'] is! Map) {
        throw Exception('Unexpected verification response from server.');
      }

      final user = Map<String, dynamic>.from(decoded['user'] as Map);
      final token = decoded['access_token']?.toString() ?? '';

      if (user['role']?.toString() != 'service_owner') {
        throw Exception('Verified account is not a Service Owner account.');
      }
      if (token.isEmpty) {
        throw Exception('No access token was returned by the server.');
      }

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => _ServiceOwnerDashboard(
            name: (user['name'] ?? 'Service Owner').toString(),
            email: (user['email'] ?? widget.email).toString(),
            token: token,
          ),
        ),
        (route) => false,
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
      appBar: AppBar(title: const Text('Verify your email')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.mark_email_read_outlined,
                      size: 64,
                      color: EventFlexTheme.accentBlue,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Check your email',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter the 6-digit verification code sent to '
                      '${widget.email}.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        labelText: '6-digit OTP',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      validator: (value) {
                        if (value == null ||
                            !RegExp(r'^\d{6}$').hasMatch(value.trim())) {
                          return 'Enter the 6-digit OTP.';
                        }
                        return null;
                      },
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _isLoading ? null : _verifyOtp,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Verify email and continue'),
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
