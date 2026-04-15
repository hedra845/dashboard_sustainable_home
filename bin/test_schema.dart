import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://aogfmteghpjhyccxrcjm.supabase.co',
    'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  try {
    final response = await supabase.from('support_messages').select().limit(1);
    print('Support Messages Data: $response');
  } catch (e) {
    print('Error fetching support_messages: $e');
  }
}
