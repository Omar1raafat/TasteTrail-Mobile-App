import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../viewmodels/notification_viewmodel.dart';
import '../Profile/user_profile.dart';
import '../Social/social.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationViewModel>().loadNotifications();
      context.read<NotificationViewModel>().markAllAsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<NotificationViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.notifications.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: viewModel.notifications.length,
            itemBuilder: (context, index) {
              final notification = viewModel.notifications[index];
              return _buildNotificationItem(notification);
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notification) {
    IconData icon;
    Color iconColor;
    String message;

    final type = notification['type'] as String;
    final actorUsername = notification['fromUsername'] as String? ?? 'Someone';
    final isRead = notification['isRead'] as bool? ?? false;
    final createdAt =
        (notification['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

    switch (type) {
      case 'like':
        icon = Icons.favorite;
        iconColor = Colors.red;
        message = 'liked your post';
        break;
      case 'comment':
        icon = Icons.chat_bubble;
        iconColor = const Color(0xFFFF6B35);
        message = 'commented on your post';
        break;
      case 'follow':
        icon = Icons.person_add;
        iconColor = Colors.blue;
        message = 'started following you';
        break;
      default:
        icon = Icons.notifications;
        iconColor = Colors.grey;
        message = 'sent you a notification';
    }

    return ListTile(
      leading: Stack(
        children: [
          GestureDetector(
            onTap: () {
              final actorId = notification['fromUserId'] as String?;
              if (actorId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UserProfileScreen(userId: actorId),
                  ),
                );
              }
            },
            child: CircleAvatar(child: Text(actorUsername[0].toUpperCase())),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
          ),
        ],
      ),
      title: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 14),
          children: [
            TextSpan(
              text: actorUsername,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: ' $message'),
          ],
        ),
      ),
      subtitle: Text(
        _getTimeAgo(createdAt),
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      tileColor: isRead ? null : Colors.blue.withValues(alpha: 0.05),
      onTap: () {
        final postId = notification['postId'] as String?;
        if (postId != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SocialScreen()),
          );
        } else if (type == 'follow') {
          final actorId = notification['fromUserId'] as String?;
          if (actorId != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UserProfileScreen(userId: actorId),
              ),
            );
          }
        }
      },
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
