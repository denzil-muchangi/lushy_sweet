import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';
import 'package:provider/provider.dart';
import '../../../../logic/providers/user_provider.dart';
import '../../../booking/presentation/screens/my_bookings_screen.dart';
import '../../../profile/presentation/screens/my_reviews_screen.dart';
import '../../../auth/presentation/screens/verification_screen.dart';
import '../../../settings/presentation/screens/notification_settings_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final SharedNotificationService _notificationService = SharedNotificationService();

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final userId = userProvider.userModel?.uid;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'NOTIFICATIONS',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationSettingsScreen()),
              );
            },
          ),
          if (userId != null)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'mark_all_read') {
                  _notificationService.markAllAsRead(userId);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'mark_all_read',
                  child: Text('Mark all as read'),
                ),
              ],
            ),
        ],
      ),
      body: userId == null
          ? const Center(child: Text('Please log in to see notifications'))
          : StreamBuilder<List<NotificationModel>>(
              stream: _notificationService.getNotifications(userId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_none, size: 64, color: Colors.grey[700]),
                        const SizedBox(height: 16),
                        const Text('No notifications yet', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                final notifications = snapshot.data!;

                // Group notifications by date
                final Map<String, List<NotificationModel>> grouped = {};
                for (var n in notifications) {
                  final date = _getDateHeader(n.timestamp);
                  if (!grouped.containsKey(date)) {
                    grouped[date] = [];
                  }
                  grouped[date]!.add(n);
                }

                return ListView.builder(
                  itemCount: grouped.length,
                  padding: const EdgeInsets.only(bottom: 24),
                  itemBuilder: (context, index) {
                    final date = grouped.keys.elementAt(index);
                    final dateNotifications = grouped[date]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                          child: Text(
                            date.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        ...dateNotifications.map((n) => _NotificationTile(
                              notification: n,
                              onTap: () {
                                _notificationService.markAsRead(n.id);
                                _handleNotificationTap(n);
                              },
                              onDelete: () {
                                _notificationService.deleteNotification(n.id);
                              },
                            )),
                      ],
                    );
                  },
                );
              },
            ),
    );
  }

  String _getDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final notificationDate = DateTime(date.year, date.month, date.day);

    if (notificationDate == today) return 'Today';
    if (notificationDate == yesterday) return 'Yesterday';
    return DateFormat.yMMMMd().format(date);
  }

  void _handleNotificationTap(NotificationModel notification) {
    final userProvider = context.read<UserProvider>();
    
    // Navigate based on notification type
    switch (notification.type) {
      case NotificationType.chat:
        // Navigate to chat tab
        userProvider.setIndex(userProvider.isEscort ? 2 : 3);
        Navigator.popUntil(context, (route) => route.isFirst);
        break;
      case NotificationType.booking:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
        );
        break;
      case NotificationType.review:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MyReviewsScreen()),
        );
        break;
      case NotificationType.verification:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const VerificationScreen()),
        );
        break;
      default:
        // Just show a dialog or snackbar if no specific route
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1A1A1D),
            title: Text(notification.title, style: const TextStyle(color: Colors.white)),
            content: Text(notification.body, style: const TextStyle(color: Colors.white70)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('CLOSE', style: TextStyle(color: Color(0xFFE2B259))),
              ),
            ],
          ),
        );
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _getNotificationColor(notification.type).withOpacity(0.1),
          child: Icon(
            _getNotificationIcon(notification.type),
            color: _getNotificationColor(notification.type),
          ),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
            color: notification.isRead ? Colors.white70 : Colors.white,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              notification.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: notification.isRead ? Colors.grey : Colors.white60),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat.yMMMd().add_jm().format(notification.timestamp),
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.chat:
        return Icons.chat_bubble_outline;
      case NotificationType.booking:
        return Icons.calendar_today_outlined;
      case NotificationType.review:
        return Icons.star_outline;
      case NotificationType.verification:
        return Icons.verified_user_outlined;
      case NotificationType.payment:
        return Icons.payment_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.chat:
        return Colors.blue;
      case NotificationType.booking:
        return Colors.green;
      case NotificationType.review:
        return Colors.amber;
      case NotificationType.verification:
        return Colors.purple;
      case NotificationType.payment:
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}
