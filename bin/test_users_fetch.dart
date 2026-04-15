import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/rest/v1/support_messages?select=user_id');
  final response = await http.get(url, headers: {
    'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
    'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
  });
  print('HTTP Response: ${response.body}');
  
  if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      final uniqueIds = data.map((e) => e['user_id']).where((id) => id != null).toSet().toList();
      print('Unique IDs: $uniqueIds');
      
      if (uniqueIds.isNotEmpty) {
          final filter = 'id=in.("${uniqueIds.join('","')}")';
          final pUrl = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/rest/v1/profiles?select=*&$filter');
          final pResp = await http.get(pUrl, headers: {
            'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
            'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
          });
          print('Profiles: ${pResp.body}');
      }
  }
}
