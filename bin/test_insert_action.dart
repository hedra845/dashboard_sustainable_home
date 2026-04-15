import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/rest/v1/user_actions');
  
  // First get a valid user id from profiles
  final profileUrl = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/rest/v1/profiles?select=id&limit=1');
  final profileRes = await http.get(profileUrl, headers: {
    'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
    'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  });
  
  String? userId;
  if (profileRes.statusCode == 200) {
    final List<dynamic> profiles = jsonDecode(profileRes.body);
    if (profiles.isNotEmpty) userId = profiles.first['id'];
  }
  
  userId ??= '00000000-0000-0000-0000-000000000000';

  final response = await http.post(
    url, 
    headers: {
      'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
      'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
      'Content-Type': 'application/json',
      'Prefer': 'return=representation'
    },
    body: jsonEncode({
      "user_id": userId,
      "action_type": "TEST_ACTION_SYSTEM_INIT",
      "co2_delta_kg": 0,
      "waste_delta_kg": 0,
      "meta": {"agent": "Gemini Admin"}
    }),
  );
  print('Insert Status: ${response.statusCode}');
  print('Insert Body: ${response.body}');
}
