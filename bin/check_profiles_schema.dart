
import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://aogfmteghpjhyccxrcjm.supabase.co',
    'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  );

  try {
    print('Checking profiles...');
    final response = await supabase.from('profiles').select().limit(1);
    if (response.isNotEmpty) {
      print('Profiles columns: ${response.first.keys.toList()}');
    } else {
      print('No profiles found');
    }
  } catch (e) {
    print('Error: $e');
  }
}
