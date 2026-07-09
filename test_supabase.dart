import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://omxraqgyelhrhqqpyzge.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9teHJhcWd5ZWxocmhxcXB5emdlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODM0MzU1MTIsImV4cCI6MjA5OTAxMTUxMn0.-xti4GEg5-NVaSml8Uwg3tuK_7hmtfn41xONsi5O_q8',
  );
  
  runApp(const TestApp());
}

class TestApp extends StatelessWidget {
  const TestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Supabase Test')),
        body: const TestPage(),
      ),
    );
  }
}

class TestPage extends StatefulWidget {
  const TestPage({super.key});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  String _status = 'Testing connection...';
  bool _isLoading = true;
  List<dynamic> _restaurants = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _testConnection();
  }

  Future<void> _testConnection() async {
    try {
      final client = Supabase.instance.client;
      
      // Test 1: Get restaurants
      final response = await client.from('restaurants').select();
      
      setState(() {
        _isLoading = false;
        _restaurants = response as List;
        _status = '✅ Connection successful!';
      });
      
      debugPrint('📊 Response: $response');
      debugPrint('🏪 Restaurants count: ${_restaurants.length}');
      
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
        _status = '❌ Connection failed';
      });
      debugPrint('❌ Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: _status.contains('✅') ? Colors.green.shade50 : 
                   _status.contains('❌') ? Colors.red.shade50 : Colors.orange.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_isLoading)
                    const CircularProgressIndicator()
                  else
                    Text(
                      _status,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                ],
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Error Details:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(fontFamily: 'monospace')),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text('Restaurants:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Expanded(
            child: _restaurants.isEmpty
                ? const Center(child: Text('No restaurants found'))
                : ListView.builder(
                    itemCount: _restaurants.length,
                    itemBuilder: (context, index) {
                      final rest = _restaurants[index];
                      return Card(
                        child: ListTile(
                          leading: rest['image_url'] != null
                              ? Image.network(
                                  rest['image_url'],
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.restaurant),
                                )
                              : const Icon(Icons.restaurant),
                          title: Text(rest['name'] ?? 'Unknown'),
                          subtitle: Text('⭐ ${rest['rating'] ?? 0} • ${rest['delivery_time'] ?? 'N/A'}'),
                          trailing: Text('\$${rest['delivery_fee'] ?? 0}'),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 10),
          Text(
            'Total: ${_restaurants.length} restaurants',
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
