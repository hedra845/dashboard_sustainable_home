import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification.dart';

class NotificationsController extends GetxController {
  final _supabase = Supabase.instance.client;
  var notifications = <NotificationModel>[].obs;
  var users = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      final response = await _supabase.from('profiles').select('id, full_name');
      users.value = List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching users: $e');
    }
  }

  Future<void> fetchNotifications() async {
    isLoading.value = true;
    try {
      final response = await _supabase
          .from('notifications')
          .select()
          .order('created_at', ascending: false);

      final List<dynamic> data = response;
      notifications.value =
          data.map((json) => NotificationModel.fromJson(json)).toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch notifications: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addNotification(
    NotificationModel notification, {
    bool sendToAll = false,
  }) async {
    try {
      if (sendToAll) {
        // Fetch all user IDs
        final allUsers = await _supabase.from('profiles').select('id');
        final List<Map<String, dynamic>> inserts = [];

        for (var user in allUsers) {
          final data = notification.toJson();
          data.remove('id');
          data['user_id'] = user['id'];
          inserts.add(data);
        }

        if (inserts.isNotEmpty) {
          await _supabase.from('notifications').insert(inserts);
        }
      } else {
        final data = notification.toJson();
        data.remove('id');
        await _supabase.from('notifications').insert(data);
      }

      fetchNotifications();
      Get.snackbar('Success', 'Notification(s) sent successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to send notification: $e');
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      await _supabase.from('notifications').delete().eq('id', id);
      notifications.removeWhere((n) => n.id == id);
      Get.snackbar('Success', 'Notification deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete notification: $e');
    }
  }
}
