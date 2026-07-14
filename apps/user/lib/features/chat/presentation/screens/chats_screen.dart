import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../logic/providers/user_provider.dart';
import '../widgets/chat_detail_view.dart';
import '../widgets/chat_list_view.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  ChatModel? selectedChat;
  final SharedChatService _chatService = SharedChatService();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;
    final currentUser = context.watch<UserProvider>().userModel;

    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return StreamBuilder<List<ChatModel>>(
      stream: _chatService.getMyChats(currentUser.uid),
      builder: (context, snapshot) {
        final chats = snapshot.data ?? [];

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: 350,
                  child: ChatListView(
                    chats: chats,
                    isWide: true,
                    selectedChat: selectedChat,
                    onChatSelected: (chat) => setState(() => selectedChat = chat),
                  ),
                ),
                const VerticalDivider(width: 1, color: Colors.white10),
                Expanded(
                  child: selectedChat == null
                      ? const Center(child: Text('Select a conversation to start chatting'))
                      : ChatDetailView(chat: selectedChat!),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: _buildAppBar(context, currentUser),
          body: ChatListView(
            chats: chats,
            isWide: false,
            onChatSelected: (chat) {
              setState(() => selectedChat = chat);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatDetailView(chat: chat),
                ),
              );
            },
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, UserModel user) {
    final userProvider = context.read<UserProvider>();
    final photoUrl = userProvider.effectivePhotoUrl ?? 
                    'https://ui-avatars.com/api/?name=${user.displayName.replaceAll(' ', '+')}&background=E2B259&color=000';

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GestureDetector(
          onTap: () {
            userProvider.setIndex(userProvider.isEscort ? 3 : 4);
          },
          child: CircleAvatar(
            backgroundImage: NetworkImage(photoUrl),
          ),
        ),
      ),
      title: Text(
        'MESSAGES',
        style: GoogleFonts.cinzel(
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.edit_note_rounded, size: 28),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
