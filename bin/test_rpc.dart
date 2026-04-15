import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://aogfmteghpjhyccxrcjm.supabase.co/rest/v1/');
  final response = await http.get(
    url, 
    headers: {
      'apikey': 'sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ',
      'Authorization': 'Bearer sb_publishable_73k_x4_-z4u13pIq25-IWQ_1Nqw1ApQ'
    }
  );
  
  if (response.body.contains("rpc")) {
      print("Found RPC endpoints!");
  } else {
      print(response.body);
  }
}
