// UI screen for the notifications feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:app/core/widgets/empty_state.dart';
import 'package:app/models/notification_model.dart';
import 'package:app/services/auth_service.dart';
import 'package:app/services/notification_service.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please log in to view notifications.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_chat_read_rounded),
            onPressed: () async {
              await NotificationService.instance.markAllRead(user.uid);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("All notifications marked as read."),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: NotificationService.instance.streamUserNotifications(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Failed to load notifications',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: "All Caught Up!",
              subtitle:
                  "We will alert you here when your order status changes.",
            );
          }

          final list = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final alert = list[index];
              return Card(
                elevation: 0,
                color: alert.isRead
                    ? Colors.white
                    : Colors.blue.shade50.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusMedium,
                  ),
                  side: BorderSide(
                    color: alert.isRead
                        ? Colors.grey.shade200
                        : Colors.blue.shade200,
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: alert.isRead
                        ? Colors.grey.shade100
                        : Colors.blue.shade100,
                    child: Icon(
                      alert.type == 'order_update'
                          ? Icons.local_shipping_rounded
                          : Icons.notifications_rounded,
                      color: alert.isRead
                          ? Colors.grey.shade700
                          : Colors.blue.shade700,
                    ),
                  ),
                  title: Text(
                    alert.title,
                    style: TextStyle(
                      fontWeight: alert.isRead
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(alert.body),
                  trailing: Text(
                    "${alert.createdAt.month}-${alert.createdAt.day}",
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
