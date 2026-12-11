import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/features/organizer/views/bookings_tab.dart';
import 'package:frontend/ui/features/organizer/views/dashboard_tab.dart';
import 'package:frontend/ui/features/organizer/views/messages_tab.dart';
import 'package:frontend/ui/features/organizer/views/my_events_tab.dart';
import 'package:frontend/ui/features/organizer/views/profile_tab.dart';
import 'package:frontend/ui/features/role_selection/views/role_selection_screen.dart';

/// Main responsive shell for Role 1 (Event Organizer / Customer) with 5 sections:
/// Home, My Events, Bookings, Messages, and Profile.
class OrganizerShellScreen extends StatefulWidget {
  const OrganizerShellScreen({super.key});

  @override
  State<OrganizerShellScreen> createState() => _OrganizerShellScreenState();
}

class _OrganizerShellScreenState extends State<OrganizerShellScreen> {
  static const List<Widget> _tabs = [
    DashboardTab(),
    MyEventsTab(),
    BookingsTab(),
    MessagesTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final scope = EventFlexScope.of(context);
    final authVm = scope.authViewModel;
    final orgVm = scope.organizerViewModel;

    return ListenableBuilder(
      listenable: Listenable.merge([authVm, orgVm]),
      builder: (context, _) {
        if (!authVm.isAuthenticated) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_clock_outlined,
                      size: 48,
                      color: EventFlexTheme.primaryPurple,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Session ended',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Please sign in again to access your Event Organizer workspace.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute<void>(
                            builder: (_) => const RoleSelectionScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text('Return to Welcome Screen'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final unreadMessages = orgVm.unreadMessagesCount;

        return LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth > 720;

            if (useRail) {
              return Scaffold(
                body: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: orgVm.selectedTabIndex,
                      onDestinationSelected: orgVm.setTab,
                      backgroundColor: EventFlexTheme.surfaceWhite,
                      indicatorColor: EventFlexTheme.primaryPurpleLight,
                      labelType: NavigationRailLabelType.all,
                      leading: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Icon(
                          Icons.event_available_rounded,
                          color: EventFlexTheme.primaryPurple,
                          size: 28,
                        ),
                      ),
                      destinations: [
                        const NavigationRailDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home_rounded),
                          label: Text('Home'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.event_note_outlined),
                          selectedIcon: Icon(Icons.event_note_rounded),
                          label: Text('My Events'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.bookmark_border_rounded),
                          selectedIcon: Icon(Icons.bookmark_rounded),
                          label: Text('Bookings'),
                        ),
                        NavigationRailDestination(
                          icon: _MessageBadgeIcon(
                            icon: Icons.chat_bubble_outline_rounded,
                            count: unreadMessages,
                          ),
                          selectedIcon: _MessageBadgeIcon(
                            icon: Icons.chat_bubble_rounded,
                            count: unreadMessages,
                          ),
                          label: const Text('Messages'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.person_outline_rounded),
                          selectedIcon: Icon(Icons.person_rounded),
                          label: Text('Profile'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: IndexedStack(
                        index: orgVm.selectedTabIndex,
                        children: _tabs,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              body: IndexedStack(
                index: orgVm.selectedTabIndex,
                children: _tabs,
              ),
              bottomNavigationBar: Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: EventFlexTheme.borderSubtle),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: orgVm.selectedTabIndex,
                  onDestinationSelected: orgVm.setTab,
                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Home',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.event_note_outlined),
                      selectedIcon: Icon(Icons.event_note_rounded),
                      label: 'My Events',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.bookmark_border_rounded),
                      selectedIcon: Icon(Icons.bookmark_rounded),
                      label: 'Bookings',
                    ),
                    NavigationDestination(
                      icon: _MessageBadgeIcon(
                        icon: Icons.chat_bubble_outline_rounded,
                        count: unreadMessages,
                      ),
                      selectedIcon: _MessageBadgeIcon(
                        icon: Icons.chat_bubble_rounded,
                        count: unreadMessages,
                      ),
                      label: 'Messages',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MessageBadgeIcon extends StatelessWidget {
  const _MessageBadgeIcon({
    required this.icon,
    required this.count,
  });

  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return Icon(icon);
    return Badge.count(
      count: count,
      backgroundColor: EventFlexTheme.primaryPurple,
      child: Icon(icon),
    );
  }
}
