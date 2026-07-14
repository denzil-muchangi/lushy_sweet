import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';
import '../models/notification_model.dart';
import 'notification_service.dart';

class SharedChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SharedNotificationService _notificationService = SharedNotificationService();

  Stream<List<ChatModel>> getMyChats(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.map((doc) => ChatModel.fromFirestore(doc)).toList();
      docs.sort((a, b) {
        final aTime = a.lastMessageTime;
        final bTime = b.lastMessageTime;
        return bTime.compareTo(aTime);
      });
      return docs;
    });
  }

  Stream<List<MessageModel>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.map((doc) => MessageModel.fromFirestore(doc)).toList();
      docs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return docs;
    });
  }

  Future<void> sendMessage(String chatId, String senderId, String text) async {
    final message = MessageModel(
      id: '',
      senderId: senderId,
      text: text,
      timestamp: DateTime.now(),
    );

    final batch = _firestore.batch();
    
    final messageRef = _firestore.collection('chats').doc(chatId).collection('messages').doc();
    batch.set(messageRef, message.toFirestore());

    batch.update(_firestore.collection('chats').doc(chatId), {
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    });

    await batch.commit();

    // Send Notification to other participant
    try {
      final chatDoc = await _firestore.collection('chats').doc(chatId).get();
      final participants = List<String>.from(chatDoc.data()?['participants'] ?? []);
      final receiverId = participants.firstWhere((id) => id != senderId, orElse: () => '');
      
      if (receiverId.isNotEmpty) {
        final senderDoc = await _firestore.collection('users').doc(senderId).get();
        final senderName = senderDoc.data()?['displayName'] ?? 'Someone';

        await _notificationService.sendNotification(
          NotificationModel(
            id: '',
            userId: receiverId,
            title: 'New message from $senderName',
            body: text,
            timestamp: DateTime.now(),
            type: NotificationType.chat,
            data: {'chatId': chatId},
          ),
        );
      }
    } catch (e) {
      print('Error sending chat notification: $e');
    }
  }

  Future<String> getOrCreateChat(String user1, String user2) async {
    // Search for existing chat
    final existing = await _firestore
        .collection('chats')
        .where('participants', arrayContains: user1)
        .get();

    for (var doc in existing.docs) {
      final participants = List<String>.from(doc.data()['participants']);
      if (participants.contains(user2)) {
        return doc.id;
      }
    }

    // Create new chat
    final newChat = await _firestore.collection('chats').add({
      'participants': [user1, user2],
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'unreadCounts': {user1: 0, user2: 0},
    });

    return newChat.id;
  }

  Future<ChatModel> getChat(String chatId) async {
    final doc = await _firestore.collection('chats').doc(chatId).get();
    return ChatModel.fromFirestore(doc);
  }
}
