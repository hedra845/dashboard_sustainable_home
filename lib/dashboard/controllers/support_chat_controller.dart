import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/chat_profile.dart';
import '../models/support_message.dart';

class SupportChatController extends GetxController {
  final _supabase = Supabase.instance.client;
  
  var users = <ChatProfile>[].obs;
  var messages = <SupportMessage>[].obs;
  var selectedUser = Rxn<ChatProfile>();
  
  var isLoadingUsers = true.obs;
  var isSending = false.obs;

  StreamSubscription? _messagesSubscription;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  @override
  void onClose() {
    _messagesSubscription?.cancel();
    super.onClose();
  }

  Future<void> fetchUsers() async {
    isLoadingUsers.value = true;
      // 1. Fetch unique user_ids from support_messages
      // We will handle errors gracefully and fallback to all profiles if needed
      List<String> uniqueIds = [];
      try {
        final msgResponse = await _supabase
            .from('support_messages')
            .select('user_id');
            
        uniqueIds = (msgResponse as List)
            .map((e) => e['user_id'])
            .where((id) => id != null)
            .map((id) => id.toString())
            .toSet()
            .toList();
      } catch (e) {
        debugPrint('Support messages fetch error: $e');
      }

      final List<ChatProfile> finalUsers = [];
      
      if (uniqueIds.isEmpty) {
        // Fallback: If no unique IDs (either RLS blocked it or table is empty), 
        // fetch ALL profiles so the admin can at least see users.
        final response = await _supabase.from('profiles').select();
        finalUsers.addAll((response as List).map((json) => ChatProfile.fromJson(json)));
      } else {
        // 2. Fetch profiles for those user_ids
        final response = await _supabase
            .from('profiles')
            .select()
            .filter('id', 'in', uniqueIds);
        final fetchedProfiles = (response as List).map((json) => ChatProfile.fromJson(json)).toList();
        finalUsers.addAll(fetchedProfiles);
        
        // Find user_ids that didn't have a profile
        final foundIds = fetchedProfiles.map((p) => p.id).toSet();
        for (final uid in uniqueIds) {
          if (!foundIds.contains(uid)) {
            finalUsers.add(ChatProfile(
              id: uid, 
              fullName: 'User ${uid.substring(0, 5)}', 
              avatarUrl: null
            ));
          }
        }
      }
      users.value = finalUsers;
    isLoadingUsers.value = false;
  }

  void selectUser(ChatProfile user) {
    selectedUser.value = user;
    messages.clear();
    
    _messagesSubscription?.cancel();
    
    // Subscribe to realtime messages for the selected user
    _messagesSubscription = _supabase
        .from('support_messages')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: true)
        .listen((data) {
      messages.value = data.map((json) => SupportMessage.fromJson(json)).toList();
    }, onError: (error) {
      debugPrint('Stream error: $error');
      // If stream fails (realtime not enabled), fallback to a standard fetch
      _fallbackFetchMessages(user.id);
    });
  }

  Future<void> _fallbackFetchMessages(String userId) async {
    try {
      final response = await _supabase
          .from('support_messages')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: true);
      final List<dynamic> data = response;
      messages.value = data.map((json) => SupportMessage.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Fallback fetch error: $e');
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || selectedUser.value == null) return;
    
    isSending.value = true;
    try {
      final msg = SupportMessage(
        id: null,
        userId: selectedUser.value!.id,
        content: text.trim(),
        isAdmin: true, // Admin is sending this message from dashboard
        createdAt: DateTime.now(),
      );
      
      await _supabase.from('support_messages').insert(msg.toJson());
      
      // If not using stream properly, we might need to manually add it 
      // but the stream should pick it up automatically.
    } catch (e) {
      debugPrint('Error sending message: $e');
      Get.snackbar('Error', 'Could not send message.');
    } finally {
      isSending.value = false;
    }
  }
}
