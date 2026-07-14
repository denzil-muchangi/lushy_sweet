import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';
import 'package:provider/provider.dart';
import '../../../../logic/providers/user_provider.dart';

class ChatTile extends StatelessWidget {
  final ChatModel chat;
  final bool isSelected;
  final VoidCallback onTap;
  
  const ChatTile({
    super.key, 
    required this.chat, 
    this.isSelected = false, 
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<UserProvider>().userModel?.uid;
    final otherUserId = chat.participants.firstWhere((id) => id != currentUserId, orElse: () => '');
    if (otherUserId.isEmpty) return const SizedBox.shrink();

    final timeStr = DateFormat.jm().format(chat.lastMessageTime);
    final SharedAuthService authService = SharedAuthService();
    
    return FutureBuilder<UserModel?>(
      future: authService.getUserProfile(otherUserId),
      builder: (context, snapshot) {
        final otherUser = snapshot.data;
        final name = otherUser?.displayName ?? 'Loading...';
        final photoUrl = otherUser?.effectivePhotoUrl ?? 'https://ui-avatars.com/api/?name=Loading&background=random';
        final unreadCount = chat.unreadCounts[currentUserId] ?? 0;
        final isOnline = false; // For now

        return ListTile(
          onTap: onTap,
          selected: isSelected,
          selectedTileColor: Colors.white.withOpacity(0.05),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Stack(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.grey[900],
                backgroundImage: (!kIsWeb) ? NetworkImage(photoUrl) : null,
                child: kIsWeb
                  ? ClipOval(
                      child: Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        width: 56,
                        height: 56,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.person, color: Colors.white24, size: 30),
                      ),
                    )
                  : null,
              ),
              if (isOnline)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    height: 14,
                    width: 14,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF0F0F12), width: 2),
                    ),
                  ),
                ),
            ],
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Text(
                timeStr,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    chat.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: unreadCount > 0 ? Colors.white : Colors.grey,
                      fontSize: 13,
                      fontWeight: unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                ),
                if (unreadCount > 0)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE2B259),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      unreadCount.toString(),
                      style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        );
      }
    );
  }
}
