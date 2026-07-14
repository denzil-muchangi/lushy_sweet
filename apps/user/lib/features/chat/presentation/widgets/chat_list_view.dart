import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared/shared.dart';
import 'chat_tile.dart';
import 'online_contacts.dart';

class ChatListView extends StatelessWidget {
  final List<ChatModel> chats;
  final bool isWide;
  final ChatModel? selectedChat;
  final Function(ChatModel) onChatSelected;

  const ChatListView({
    super.key,
    required this.chats,
    required this.isWide,
    this.selectedChat,
    required this.onChatSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isWide) ...[
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'MESSAGES',
              style: GoogleFonts.cinzel(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                fontSize: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
        const OnlineContacts(),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            'Recent Conversations',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (context, index) => Divider(
              color: Colors.white.withOpacity(0.05),
              indent: 80,
              endIndent: 16,
            ),
            itemBuilder: (context, index) {
              final chat = chats[index];
              return ChatTile(
                chat: chat,
                isSelected: selectedChat?.id == chat.id,
                onTap: () => onChatSelected(chat),
              );
            },
          ),
        ),
      ],
    );
  }
}
