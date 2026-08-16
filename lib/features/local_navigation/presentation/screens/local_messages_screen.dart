import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/local_repository.dart';
import '../../data/models/local_conversation.dart';

class LocalMessagesScreen extends StatelessWidget {
  LocalMessagesScreen({
    super.key,
    required this.onConversationTap,
  });

  final ValueChanged<String> onConversationTap;
  final LocalRepository _repository = LocalRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Messages',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.6,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Conversations with travelers and the local community.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<LocalConversation>>(
                stream: _repository.watchConversations(),
                builder: (context, snapshot) {
                  final conversations =
                      snapshot.data ?? const <LocalConversation>[];

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary),
                    );
                  }

                  if (conversations.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'No conversations yet. When you connect with a traveler, messages will appear here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    itemCount: conversations.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: AppColors.border, height: 1),
                    itemBuilder: (context, index) {
                      final conversation = conversations[index];

                      return ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 8),
                        onTap: () => onConversationTap(conversation.id),
                        leading: CircleAvatar(
                          radius: 25,
                          backgroundColor: AppColors.softOrange,
                          backgroundImage: conversation.otherUserPhoto == null
                              ? null
                              : NetworkImage(conversation.otherUserPhoto!),
                          child: conversation.otherUserPhoto == null
                              ? const Icon(
                                  Icons.person_rounded,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                        title: Text(
                          conversation.otherUserName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          conversation.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        trailing: conversation.unreadCount == 0
                            ? const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textSecondary,
                              )
                            : Container(
                                constraints:
                                    const BoxConstraints(minWidth: 24),
                                height: 24,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  conversation.unreadCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
