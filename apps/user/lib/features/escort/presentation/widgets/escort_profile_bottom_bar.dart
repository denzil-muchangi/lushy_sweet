import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../chat/presentation/widgets/chat_detail_view.dart';
import '../../../booking/presentation/screens/booking_screen.dart';

class EscortProfileBottomBar extends StatefulWidget {
  final bool isWide;
  final Escort escort;

  const EscortProfileBottomBar({super.key, required this.isWide, required this.escort});

  @override
  State<EscortProfileBottomBar> createState() => _EscortProfileBottomBarState();
}

class _EscortProfileBottomBarState extends State<EscortProfileBottomBar> {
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
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.isWide ? MediaQuery.of(context).size.width * 0.15 : 20,
        vertical: 20,
      ),
      color: AppTheme.backgroundDark,
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isStartingChat ? null : () => _startChat(context),
                icon: _isStartingChat 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.chat_bubble_outline),
                label: const Text('MESSAGE'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryGold,
                  side: const BorderSide(color: AppTheme.primaryGold),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingScreen(escort: widget.escort),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('BOOK NOW', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
