import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/core/utils/formatters.dart';
import 'package:frontend/ui/core/widgets/app_cards.dart';
import 'package:frontend/ui/features/organizer/views/discover_businesses_screen.dart';
import 'package:frontend/ui/features/organizer/views/notifications_sheet.dart';

/// Scoped Organizer <-> Service Owner demo messages tab & notification shortcut.
class MessagesTab extends StatelessWidget {
  const MessagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => showNotificationsSheet(context),
            icon: Badge.count(
              count: orgVm.unreadNotificationsCount,
              isLabelVisible: orgVm.unreadNotificationsCount > 0,
              backgroundColor: EventFlexTheme.primaryPurple,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              children: [
                const DemoModeBanner(
                  title: 'Demo Messaging Interface',
                  description:
                      'Conversations are scoped to your organizer session and stored locally in memory. Messages are not delivered to real external users.',
                ),
                const SizedBox(height: 14),
                if (orgVm.conversations.isEmpty)
                  EmptyStateView(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'No conversations yet',
                    subtitle:
                        'Open any Service Owner business profile to start a demo inquiry.',
                    actionLabel: 'Discover Businesses',
                    onAction: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const DiscoverBusinessesScreen(),
                        ),
                      );
                    },
                  )
                else
                  ...orgVm.conversations.map((thread) {
                    final lastMsg = thread.lastMessage;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SurfaceCard(
                        onTap: () {
                          orgVm.markConversationRead(thread.id);
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ConversationScreen(
                                conversationId: thread.id,
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: EventFlexTheme.accentBlueLight,
                              child: Text(
                                thread.businessName[0].toUpperCase(),
                                style: const TextStyle(
                                  color: EventFlexTheme.accentBlue,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          thread.businessName,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                      ),
                                      if (lastMsg != null)
                                        Text(
                                          AppFormatters.relativeTime(
                                            lastMsg.sentAt,
                                          ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Owner: ${thread.ownerName} • ${thread.eventName}',
                                    style: const TextStyle(
                                      color: EventFlexTheme.primaryPurple,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    lastMsg?.body ??
                                        'Tap to send a demo message',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (thread.unreadCount > 0) ...[
                              const SizedBox(width: 8),
                              CircleAvatar(
                                radius: 10,
                                backgroundColor: EventFlexTheme.primaryPurple,
                                child: Text(
                                  '${thread.unreadCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Demo conversation thread screen between the Organizer and a Service Owner.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _messageCtrl = TextEditingController();

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _messageCtrl.text.trim();
    if (text.isEmpty) return;

    final scope = EventFlexScope.of(context);
    scope.organizerViewModel.sendDemoMessage(
      conversationId: widget.conversationId,
      organizerId: scope.authViewModel.currentUser?.id ?? 'org-demo-1',
      body: text,
    );
    _messageCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final orgVm = EventFlexScope.of(context).organizerViewModel;

    return ListenableBuilder(
      listenable: orgVm,
      builder: (context, _) {
        final thread = orgVm.conversations.firstWhere(
          (c) => c.id == widget.conversationId,
        );

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  thread.businessName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Owner: ${thread.ownerName} • Demo Chat',
                  style: const TextStyle(
                    fontSize: 12,
                    color: EventFlexTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 6, 16, 6),
                  child: DemoModeBanner(
                    title: 'Demo Conversation',
                    description:
                        'Messages sent here stay in local demo memory and are not transmitted to an external user.',
                  ),
                ),
                Expanded(
                  child: thread.messages.isEmpty
                      ? const EmptyStateView(
                          icon: Icons.chat_outlined,
                          title: 'Start the conversation',
                          subtitle:
                              'Ask the Service Owner about availability, menus, or event setup details.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: thread.messages.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final msg = thread.messages[index];
                            final align = msg.isFromOrganizer
                                ? Alignment.centerRight
                                : Alignment.centerLeft;
                            final bg = msg.isFromOrganizer
                                ? EventFlexTheme.primaryPurple
                                : EventFlexTheme.surfaceWhite;
                            final fg = msg.isFromOrganizer
                                ? Colors.white
                                : EventFlexTheme.textPrimary;

                            return Align(
                              alignment: align,
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 320),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: msg.isFromOrganizer
                                        ? null
                                        : Border.all(
                                            color: EventFlexTheme.borderSubtle,
                                          ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        msg.body,
                                        style: TextStyle(color: fg),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        AppFormatters.relativeTime(msg.sentAt),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: msg.isFromOrganizer
                                              ? Colors.white70
                                              : EventFlexTheme.textMuted,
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
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                  decoration: const BoxDecoration(
                    color: EventFlexTheme.surfaceWhite,
                    border: Border(
                      top: BorderSide(color: EventFlexTheme.borderSubtle),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageCtrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Write a demo message...',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _send,
                        style: IconButton.styleFrom(
                          backgroundColor: EventFlexTheme.primaryPurple,
                        ),
                        tooltip: 'Send message',
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
