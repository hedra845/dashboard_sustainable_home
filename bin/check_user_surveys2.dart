import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://aogfmteghpjhyccxrcjm.supabase.co',
    'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  try {
    print('Checking user_surveys2...');
    final response = await supabase.from('user_surveys2').select().limit(1);
    print('user_surveys2 Data: $response');
  } catch (e) {
    print('Error fetching user_surveys2: $e');
  }
}
