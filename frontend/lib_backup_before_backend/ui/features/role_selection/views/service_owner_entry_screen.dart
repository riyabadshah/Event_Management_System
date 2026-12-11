import 'package:flutter/material.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/features/auth/views/organizer_login_screen.dart';

/// Clearly defined entry route for Role 2 (Service Owner / Business Boss).
///
/// Preserves the Role 2 entry point without implementing staff logins.
class ServiceOwnerEntryScreen extends StatelessWidget {
  const ServiceOwnerEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Owner Portal'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SurfaceCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: EventFlexTheme.accentBlueLight,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.storefront_rounded,
                                color: EventFlexTheme.accentBlue,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ROLE 2 ENTRY POINT',
                                    style: TextStyle(
                                      color: EventFlexTheme.accentBlue,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Service Owner / Business Boss',
                                    style: textTheme.titleLarge,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'This dedicated route connects to the Service Owner / Business Boss module, where verified business owners manage incoming organizer inquiries, submit quotations, accept bookings, and assign their internal crew.',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        const _CapabilityTile(
                          icon: Icons.request_quote_rounded,
                          title: 'Quotations & Proposals',
                          subtitle:
                              'Respond to event requirements with itemized pricing.',
                        ),
                        const SizedBox(height: 10),
                        const _CapabilityTile(
                          icon: Icons.groups_rounded,
                          title: 'Owner-Managed Crew Roster',
                          subtitle:
                              'Assign waiters, decorators, photographers, and helpers internally — no separate staff logins.',
                        ),
                        const SizedBox(height: 10),
                        const _CapabilityTile(
                          icon: Icons.timeline_rounded,
                          title: 'Live Delivery Milestones',
                          subtitle:
                              'Update setup and execution status for event organizers.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const DemoModeBanner(
                    title: 'Role 1 Scope Active',
                    description:
                        'This build implements the complete Event Organizer / Customer module (Role 1). Use the actions below to switch to Role 1 or return to role selection.',
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Switch to Event Organizer Sign In',
                    icon: Icons.login_rounded,
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const OrganizerLoginScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: 'Back to Role Selection',
                    icon: Icons.arrow_back_rounded,
                    color: EventFlexTheme.accentBlue,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CapabilityTile extends StatelessWidget {
  const _CapabilityTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EventFlexTheme.scaffoldBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: EventFlexTheme.accentBlue, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: EventFlexTheme.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: EventFlexTheme.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
