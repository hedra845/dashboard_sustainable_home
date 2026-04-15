import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://aogfmteghpjhyccxrcjm.supabase.co',
    'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  try {
    final response = await supabase.from('user_actions').select().limit(1);
    print('user_actions Data: $response');
  } catch (e) {
    print('Error fetching user_actions: $e');
  }
}
