import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'injection.dart';
import 'app.dart';
import 'data/datasources/local/database_setup.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await supabase.Supabase.initialize(
    url: 'https://omxraqgyelhrhqqpyzge.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9teHJhcWd5ZWxocmhxcXB5emdlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODM0MzU1MTIsImV4cCI6MjA5OTAxMTUxMn0.-xti4GEg5-NVaSml8Uwg3tuK_7hmtfn41xONsi5O_q8',
  );
  
  // Initialize database tables (checks if profiles table exists)
  final dbSetup = DatabaseSetup(supabase.Supabase.instance.client);
  await dbSetup.initializeTables();
  
  await initDependencies();
  runApp(const FoodHubApp());
}
