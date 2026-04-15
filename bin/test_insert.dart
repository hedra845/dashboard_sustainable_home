import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  await Supabase.initialize(
    url: 'https://aogfmteghpjhyccxrcjm.supabase.co',
    anonKey: 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );
  
  final supabase = Supabase.instance.client;

  try {
      final response = await supabase.from('support_messages').insert({
        'user_id': '6d899a81-9bee-4c8b-b1d6-7af2a1111111', // Dummy valid UUID format
        'content': 'Test message from script',
        'is_admin': true,
      });
      print('Insert success: $response');
  } catch (e) {
      print('Insert Error: $e');
  }
}
