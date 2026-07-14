import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../chat/presentation/widgets/chat_detail_view.dart';

class EscortProfileActions extends StatefulWidget {
  final Escort escort;
  const EscortProfileActions({super.key, required this.escort});

  @override
  State<EscortProfileActions> createState() => _EscortProfileActionsState();
}

class _EscortProfileActionsState extends State<EscortProfileActions> {
  bool _isStartingChat = false;

  Future<void> _startChat(BuildContext context) async {
    final userProvider = context.read<UserProvider>();
    if (!userProvider.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to send a message')),
      );
      return;
    }

    setState(() => _isStartingChat = true);

    try {
      final chatService = SharedChatService();
      final chatId = await chatService.getOrCreateChat(
        userProvider.userModel!.uid,
        widget.escort.id,
      );

      final chat = await chatService.getChat(chatId);

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailView(chat: chat),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting chat: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isStartingChat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildCircleAction(
          icon: Icons.chat_bubble_outline,
          label: 'Message',
          onTap: _isStartingChat ? null : () => _startChat(context),
          isLoading: _isStartingChat,
        ),
        const SizedBox(width: 20),
        _buildCircleAction(icon: Icons.videocam_outlined, label: 'Video Call', onTap: () {}),
        const SizedBox(width: 20),
        _buildCircleAction(icon: Icons.star_border, label: 'Review', onTap: () {}),
      ],
    );
  }

  Widget _buildCircleAction({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white10),
              color: AppTheme.surfaceDark,
            ),
            child: isLoading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold))
                : Icon(icon, color: AppTheme.primaryGold, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }
}

