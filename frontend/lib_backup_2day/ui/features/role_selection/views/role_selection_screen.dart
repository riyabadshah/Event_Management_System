import 'package:flutter/material.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/brand_logo.dart';
import 'package:frontend/ui/features/auth/views/organizer_login_screen.dart';
import 'package:frontend/ui/features/role_selection/views/service_owner_entry_screen.dart';

/// Initial application entry screen allowing the user to select between the
/// two EventFlex account roles: Event Organizer and Service Owner / Business Boss.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 640;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isWide ? 820 : 520),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const EventFlexBrandLogo(),
                      const SizedBox(height: 24),
                      Text(
                        'Welcome to EventFlex',
                        style: textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Plan your event. Discover trusted professionals. Manage everything in one place.',
                        style: textTheme.bodyLarge?.copyWith(
                          color: EventFlexTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const EventHeroIllustration(),
                      const SizedBox(height: 24),
                      Text(
                        'Choose your role to continue',
                        style: textTheme.titleMedium?.copyWith(
                          color: EventFlexTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _RoleCard(
                                title: 'Event Organizer',
                                badge: 'Role 1 • Customer',
                                description:
                                    'Create events, post service requirements, compare quotations, book providers, and track live event progress.',
                                icon: Icons.event_note_rounded,
                                accentColor: EventFlexTheme.primaryPurple,
                                accentSurface: EventFlexTheme.primaryPurpleLight,
                                onContinue: () => _openOrganizerAuth(context),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _RoleCard(
                                title: 'Service Owner / Business Boss',
                                badge: 'Role 2 • Provider',
                                description:
                                    'Manage your service business, send quotations, confirm bookings, and coordinate your assigned crew.',
                                icon: Icons.storefront_rounded,
                                accentColor: EventFlexTheme.accentBlue,
                                accentSurface: EventFlexTheme.accentBlueLight,
                                onContinue: () => _openServiceOwnerEntry(context),
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _RoleCard(
                          title: 'Event Organizer',
                          badge: 'Role 1 • Customer',
                          description:
                              'Create events, post service requirements, compare quotations, book providers, and track live event progress.',
                          icon: Icons.event_note_rounded,
                          accentColor: EventFlexTheme.primaryPurple,
                          accentSurface: EventFlexTheme.primaryPurpleLight,
                          onContinue: () => _openOrganizerAuth(context),
                        ),
                        const SizedBox(height: 14),
                        _RoleCard(
                          title: 'Service Owner / Business Boss',
                          badge: 'Role 2 • Provider',
                          description:
                              'Manage your service business, send quotations, confirm bookings, and coordinate your assigned crew.',
                          icon: Icons.storefront_rounded,
                          accentColor: EventFlexTheme.accentBlue,
                          accentSurface: EventFlexTheme.accentBlueLight,
                          onContinue: () => _openServiceOwnerEntry(context),
                        ),
                      ],
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'Team members (waiters, decorators, helpers, photographers) are managed directly by their Service Owner.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: EventFlexTheme.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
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

  void _openOrganizerAuth(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const OrganizerLoginScreen(),
      ),
    );
  }

  void _openServiceOwnerEntry(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ServiceOwnerEntryScreen(),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.badge,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.accentSurface,
    required this.onContinue,
  });

  final String title;
  final String badge;
  final String description;
  final IconData icon;
  final Color accentColor;
  final Color accentSurface;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onContinue,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 25),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accentSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            backgroundColor: accentColor,
            onPressed: onContinue,
          ),
        ],
      ),
    );
  }
}
