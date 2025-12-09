import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/widgets/empty_state_widget.dart';

// Mock data model for a conversation
class Conversation {
  final String senderName;
  final String lastMessage;
  final DateTime timestamp;
  final bool isRead;
  final String? avatarUrl;

  Conversation({
    required this.senderName,
    required this.lastMessage,
    required this.timestamp,
    this.isRead = false,
    this.avatarUrl,
  });
}

class MessagePage extends StatelessWidget {
  const MessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Mock data for demonstration purposes
    final List<Conversation> conversations = [
      Conversation(
        senderName: 'VibeBuy Support',
        lastMessage: 'Hello! How can we help you today?',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        isRead: false,
      ),
      Conversation(
        senderName: 'VibeBuy Official Store',
        lastMessage: 'Your order #e9AhDvb9 has been shipped!',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        isRead: true,
        avatarUrl: 'https://placehold.co/100x100/7B1FA2/FFFFFF?text=VB', // Placeholder
      ),
      Conversation(
        senderName: 'Customer Support',
        lastMessage: 'We have received your inquiry and will get back to you shortly.',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
      appBar: AppBar(
        title: Text(l10n.message),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: theme.colorScheme.surface,
        elevation: 1,
      ),
      body: conversations.isEmpty
          ? EmptyStateWidget(
              icon: Icons.chat_bubble_outline,
              message: l10n.noMessages, // You'll need to add this to your l10n files
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppDimensions.p16),
              itemCount: conversations.length,
              itemBuilder: (context, index) {
                final conversation = conversations[index];
                // The first item is now a special "Support Chat" tile
                if (index == 0) {
                  return _SupportChatTile(conversation: conversation);
                }
                return _MessageTile(conversation: conversation);
              },
            ),
    );
  }
}

/// A special tile for the Support Chatbot with a distinct design
class _SupportChatTile extends StatelessWidget {
  final Conversation conversation;
  const _SupportChatTile({required this.conversation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: AppDimensions.p16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.r12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppDimensions.p12),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.support_agent,
            size: 30,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          conversation.senderName,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          conversation.lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Navigate to the support chat page
          context.push(AppRoutes.supportChat);
        },
      ),
    );
  }
}


/// A helper widget to display a single conversation tile.
class _MessageTile extends StatelessWidget {
  final Conversation conversation;
  const _MessageTile({required this.conversation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.p8),
      child: ListTile(
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: theme.colorScheme.secondaryContainer,
          backgroundImage: conversation.avatarUrl != null
              ? CachedNetworkImageProvider(conversation.avatarUrl!)
              : null,
          child: conversation.avatarUrl == null
              ? Text(
                  conversation.senderName[0],
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                )
              : null,
        ),
        title: Text(
          conversation.senderName,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: conversation.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Text(
          conversation.lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: conversation.isRead
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onSurface,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              DateFormat.jm().format(conversation.timestamp),
              style: theme.textTheme.bodySmall,
            ),
            if (!conversation.isRead) ...[
              AppDimensions.verticalSpaceSmall,
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ]
          ],
        ),
        onTap: () {
          // TODO: Navigate to the individual chat screen for this conversation
        },
      ),
    );
  }
}
