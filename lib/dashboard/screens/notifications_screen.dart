import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/notifications_controller.dart';
import '../models/notification.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NotificationsController());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Notifications History',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showNotificationDialog(context, controller),
                  icon: const Icon(Icons.send),
                  label: const Text('Send New Notification'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ListView.builder(
                  itemCount: controller.notifications.length,
                  itemBuilder: (context, index) {
                    final notification = controller.notifications[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getKindColor(
                            notification.kind,
                          ).withValues(alpha: 0.1),
                          child: Icon(
                            _getKindIcon(notification.kind),
                            color: _getKindColor(notification.kind),
                          ),
                        ),
                        title: Text(notification.title),
                        subtitle: Text(notification.body),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed:
                              () => controller.deleteNotification(
                                notification.id,
                              ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getKindIcon(String kind) {
    switch (kind) {
      case 'challenge':
        return Icons.emoji_events;
      case 'tip':
        return Icons.lightbulb;
      case 'news':
        return Icons.article;
      default:
        return Icons.notifications;
    }
  }

  Color _getKindColor(String kind) {
    switch (kind) {
      case 'challenge':
        return Colors.orange;
      case 'tip':
        return Colors.green;
      case 'news':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  void _showNotificationDialog(
    BuildContext context,
    NotificationsController controller,
  ) {
    final title = TextEditingController();
    final body = TextEditingController();
    final kind = 'news'.obs;
    final selectedUserId = 'all'.obs; // 'all' or specific user id

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Send Notification'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: title,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  TextField(
                    controller: body,
                    decoration: const InputDecoration(labelText: 'Body'),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Type:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Obx(
                    () => DropdownButton<String>(
                      value: kind.value,
                      isExpanded: true,
                      items:
                          ['news', 'tip', 'challenge']
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e.toUpperCase()),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => kind.value = v ?? 'news',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Send to:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Obx(
                    () => DropdownButton<String>(
                      value: selectedUserId.value,
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(
                          value: 'all',
                          child: Text('ALL USERS'),
                        ),
                        ...controller.users.map(
                          (user) => DropdownMenuItem(
                            value: user['id'].toString(),
                            child: Text(user['full_name'] ?? 'Unknown User'),
                          ),
                        ),
                      ],
                      onChanged: (v) => selectedUserId.value = v ?? 'all',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (title.text.isEmpty || body.text.isEmpty) {
                    Get.snackbar('Error', 'Please fill all fields');
                    return;
                  }

                  final isAll = selectedUserId.value == 'all';
                  final newNotification = NotificationModel(
                    id: '',
                    userId: isAll ? '' : selectedUserId.value,
                    kind: kind.value,
                    title: title.text,
                    body: body.text,
                    data: {},
                    isRead: false,
                    createdAt: DateTime.now(),
                  );

                  controller.addNotification(newNotification, sendToAll: isAll);
                  Get.back();
                },
                child: const Text('Send'),
              ),
            ],
          ),
    );
  }
}
