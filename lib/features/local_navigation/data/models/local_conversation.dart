import 'package:cloud_firestore/cloud_firestore.dart';

class LocalConversation {
  const LocalConversation({
    required this.id,
    required this.otherUserName,
    required this.otherUserPhoto,
    required this.lastMessage,
    required this.updatedAt,
    required this.unreadCount,
  });

  final String id;
  final String otherUserName;
  final String? otherUserPhoto;
  final String lastMessage;
  final DateTime? updatedAt;
  final int unreadCount;

  factory LocalConversation.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String uid,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final names = Map<String, dynamic>.from(
      data['participantNames'] as Map? ?? const {},
    );
    final photos = Map<String, dynamic>.from(
      data['participantPhotos'] as Map? ?? const {},
    );
    final unread = Map<String, dynamic>.from(
      data['unreadCounts'] as Map? ?? const {},
    );

    final participants =
        List<String>.from(data['participantIds'] as List? ?? const []);
    final otherMatches = participants.where((id) => id != uid);
    final String? otherId = otherMatches.isEmpty ? null : otherMatches.first;

    return LocalConversation(
      id: doc.id,
      otherUserName:
          otherId == null ? 'Conversation' : names[otherId] as String? ?? 'Traveler',
      otherUserPhoto:
          otherId == null ? null : photos[otherId] as String?,
      lastMessage: data['lastMessage'] as String? ?? '',
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      unreadCount: (unread[uid] as num?)?.toInt() ?? 0,
    );
  }
}

