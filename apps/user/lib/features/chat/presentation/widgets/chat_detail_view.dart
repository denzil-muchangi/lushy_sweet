import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../logic/providers/user_provider.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../escort/presentation/screens/escort_profile_screen.dart';
import 'message_input.dart';

class ChatDetailView extends StatelessWidget {
  final ChatModel chat;

  const ChatDetailView({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<UserProvider>().userModel?.uid;
    final otherUserId = chat.participants.firstWhere((id) => id != currentUserId, orElse: () => '');
    
    if (otherUserId.isEmpty) {
      return const Scaffold(body: Center(child: Text('Invalid chat participants')));
    }

    final SharedAuthService authService = SharedAuthService();
    final SharedChatService chatService = SharedChatService();

    return FutureBuilder<UserModel?>(
      future: authService.getUserProfile(otherUserId),
      builder: (context, userSnapshot) {
        final otherUser = userSnapshot.data;
        final name = otherUser?.displayName ?? 'Loading...';
        final photoUrl = otherUser?.photoUrl ?? 'https://ui-avatars.com/api/?name=Loading&background=random';

        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF1A1A1D),
            title: InkWell(
              onTap: () {
                if (otherUser != null && otherUser.role == 'escort') {
                  final escort = Escort.fromFirestore(otherUser.uid, otherUser.toFirestore());
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EscortProfileScreen(escort: escort),
                    ),
                  );
                }
              },
              child: Row(
                children: [
                  CircleAvatar(radius: 18, backgroundImage: NetworkImage(photoUrl)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      if (otherUser?.role == 'escort')
                        const Text('View Profile', style: TextStyle(color: Color(0xFFE2B259), fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(icon: const Icon(Icons.videocam_outlined), onPressed: () {}),
              IconButton(icon: const Icon(Icons.call_outlined), onPressed: () {}),
              IconButton(icon: const Icon(Icons.info_outline), onPressed: () {}),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: StreamBuilder<List<MessageModel>>(
                  stream: chatService.getMessages(chat.id),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final messages = snapshot.data ?? [];
                    if (messages.isEmpty) {
                      return const Center(child: Text('No messages yet. Say hi!'));
                    }
                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isMe = message.senderId == currentUserId;
                        return _MessageBubble(message: message, isMe: isMe);
                      },
                    );
                  },
                ),
              ),
              MessageInput(chatId: chat.id),
            ],
          ),
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;

  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFE2B259) : const Color(0xFF252528),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 16),
          ),
        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(color: isMe ? Colors.black : Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat.jm().format(message.timestamp),
              style: TextStyle(
                color: (isMe ? Colors.black : Colors.grey).withOpacity(0.6),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
