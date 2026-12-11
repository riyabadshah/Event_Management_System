import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/validators.dart';
import 'package:frontend/ui/core/widgets/app_buttons.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/core/widgets/app_text_fields.dart';
import 'package:frontend/ui/features/organizer/views/discover_businesses_screen.dart';
import 'package:frontend/ui/features/organizer/views/my_quotations_screen.dart';
import 'package:frontend/ui/features/role_selection/views/role_selection_screen.dart';

/// Organizer Profile & Settings tab with editable permitted details,
/// workspace shortcuts, notification preferences, policies, and logout.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final authVm = EventFlexScope.of(context).authViewModel;
    final user = authVm.currentUser;
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    final cityCtrl = TextEditingController(text: user.city);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EventFlexTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Edit Profile'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: nameCtrl,
                    label: 'Full name *',
                    validator: AppValidators.fullName,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: phoneCtrl,
                    label: 'Phone number *',
                    keyboardType: TextInputType.phone,
                    validator: AppValidators.phone,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: cityCtrl,
                    label: 'City *',
                    validator: (v) =>
                        AppValidators.requiredField(v, label: 'City'),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EventFlexTheme.primaryPurple,
            ),
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final ok = await authVm.updateProfile(
                fullName: nameCtrl.text,
                phone: phoneCtrl.text,
                city: cityCtrl.text,
              );
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated for this demo session.'),
                    backgroundColor: EventFlexTheme.successGreen,
                  ),
                );
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    cityCtrl.dispose();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EventFlexTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Log out of EventFlex?'),
        content: const Text(
          'You will be signed out of your Event Organizer session and returned to the welcome screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: EventFlexTheme.errorRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final scope = EventFlexScope.of(context);
      await scope.authViewModel.logout();
      scope.organizerViewModel.clearSession();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const RoleSelectionScreen(),
        ),
        (route) => false,
      );
    }
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EventFlexTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(
            body,
            style: const TextStyle(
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
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = EventFlexScope.of(context);
    final authVm = scope.authViewModel;
    final orgVm = scope.organizerViewModel;
    final user = authVm.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Organizer Profile & Settings'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              children: [
                SurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: EventFlexTheme.primaryPurpleLight,
                            child: Text(
                              user?.initials ?? 'EF',
                              style: const TextStyle(
                                color: EventFlexTheme.primaryPurple,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.fullName ?? 'Event Organizer',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user?.email ?? '',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  '${user?.phone ?? ''} • ${user?.city ?? ''}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit profile',
                            onPressed: () => _showEditProfileDialog(context),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: EventFlexTheme.primaryPurple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: EventFlexTheme.scaffoldBackground,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Role: Event Organizer (Customer) • ${user?.isDemoAccount == true ? 'Local Demo Session' : 'Authenticated'}',
                          style: const TextStyle(
                            color: EventFlexTheme.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Quick Shortcuts
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.event_note_rounded,
                          color: EventFlexTheme.primaryPurple,
                        ),
                        title: const Text('My Events'),
                        subtitle: Text('${orgVm.totalEventsCount} event(s)'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => orgVm.setTab(1),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(
                          Icons.bookmark_rounded,
                          color: EventFlexTheme.accentBlue,
                        ),
                        title: const Text('My Bookings'),
                        subtitle: Text(
                          '${orgVm.activeBookingsCount} active booking(s)',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => orgVm.setTab(2),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(
                          Icons.request_quote_outlined,
                          color: EventFlexTheme.warningAmber,
                        ),
                        title: const Text('My Quotations'),
                        subtitle: Text(
                          '${orgVm.pendingQuotationsCount} pending / received',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const MyQuotationsScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(
                          Icons.storefront_outlined,
                          color: EventFlexTheme.successGreen,
                        ),
                        title: const Text('Discover Service Businesses'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DiscoverBusinessesScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Notification Preferences
                if (user != null)
                  SurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notification Settings (Demo)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Quotation updates'),
                          value: user.profile.notifyQuotations,
                          activeTrackColor: EventFlexTheme.primaryPurple,
                          onChanged: (v) => authVm.updateProfile(
                            fullName: user.fullName,
                            phone: user.phone,
                            city: user.city,
                            notifyQuotations: v,
                          ),
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Booking progress milestones'),
                          value: user.profile.notifyBookingProgress,
                          activeTrackColor: EventFlexTheme.primaryPurple,
                          onChanged: (v) => authVm.updateProfile(
                            fullName: user.fullName,
                            phone: user.phone,
                            city: user.city,
                            notifyBookingProgress: v,
                          ),
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Event reminders'),
                          value: user.profile.notifyEventReminders,
                          activeTrackColor: EventFlexTheme.primaryPurple,
                          onChanged: (v) => authVm.updateProfile(
                            fullName: user.fullName,
                            phone: user.phone,
                            city: user.city,
                            notifyEventReminders: v,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),

                // Support & Legal
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.help_outline_rounded),
                        title: const Text('Help & Support'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showInfoDialog(
                          context,
                          title: 'EventFlex Support',
                          body:
                              'Need help with an event or booking?\n\n'
                              '• Open any Booking Details page and tap "Report / Support" to log an issue.\n'
                              '• In Demo Mode, data is stored in temporary local memory and resets on app restart.',
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: const Text('Privacy Policy & Terms'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showInfoDialog(
                          context,
                          title: 'Privacy Policy & Terms',
                          body:
                              'EventFlex has exactly two account roles: Event Organizer and Service Owner.\n\n'
                              '• Team members (waiters, decorators, photographers, helpers) are managed solely by their Service Owner.\n'
                              '• No passwords, tokens, or payment card details are collected or exposed in this demo build.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SecondaryButton(
                  label: 'Logout',
                  color: EventFlexTheme.errorRed,
                  icon: Icons.logout_rounded,
                  onPressed: () => _confirmLogout(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
