import 'dart:io';
import 'dart:convert';

void main() async {
  print('🔄 Testing Supabase Connection...\n');
  
  // Supabase project URL and anon key
  final url = 'https://omxraqgyelhrhqqpyzge.supabase.co';
  final anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9teHJhcWd5ZWxocmhxcXB5emdlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODM0MzU1MTIsImV4cCI6MjA5OTAxMTUxMn0.-xti4GEg5-NVaSml8Uwg3tuK_7hmtfn41xONsi5O_q8';
  
  try {
    // Test 1: GET restaurants
    print('📡 Test 1: Fetching restaurants...');
    final response = await HttpClient().getUrl(
      Uri.parse('$url/rest/v1/restaurants?select=*&limit=5'),
    );
    response.headers.add('apikey', anonKey);
    response.headers.add('Authorization', 'Bearer $anonKey');
    response.headers.add('Content-Type', 'application/json');
    
    final httpResponse = await response.close();
    final body = await httpResponse.transform(utf8.decoder).join();
    
    print('   Status: ${httpResponse.statusCode}');
    
    if (httpResponse.statusCode == 200) {
      print('   ✅ Connection SUCCESSFUL!\n');
      
      final data = jsonDecode(body);
      if (data is List && data.isNotEmpty) {
        print('📊 Found ${data.length} restaurants:\n');
        for (var rest in data) {
          print('   🍕 ${rest['name']}');
          print('      Rating: ⭐ ${rest['rating']}');
          print('      Delivery: ${rest['delivery_time']}');
          print('');
        }
      } else {
        print('   ⚠️ No restaurants found (database might be empty)');
        print('   💡 Run the SQL schema first!\n');
      }
    } else {
      print('   ❌ Error: $body\n');
    }
    
    // Test 2: Check tables exist
    print('📡 Test 2: Checking if tables exist...');
    final tablesResponse = await HttpClient().getUrl(
      Uri.parse('$url/rest/v1/?apikey=$anonKey'),
    );
    final tablesHttpResponse = await tablesResponse.close();
    print('   Status: ${tablesHttpResponse.statusCode}');
    
    if (tablesHttpResponse.statusCode == 200) {
      print('   ✅ Database accessible!\n');
    }
    
  } catch (e) {
    print('❌ Connection Failed: $e\n');
  }
  
  print('=' * 50);
  print('Test complete!');
}
