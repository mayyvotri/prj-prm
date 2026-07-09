import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseSetup {
  final SupabaseClient _client;

  DatabaseSetup(this._client);

  Future<void> initializeTables() async {
    // Check and create profiles table if needed
    await _ensureProfilesTable();
  }

  Future<void> _ensureProfilesTable() async {
    try {
      // Try to query the profiles table
      await _client.from('profiles').select('id').limit(1);
    } catch (e) {
      // Table doesn't exist - log for user to create manually
      print('Warning: profiles table does not exist.');
      print('Please create it in Supabase Dashboard > SQL Editor:');
      print('''
CREATE TABLE profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  email TEXT NOT NULL,
  full_name TEXT NOT NULL,
  phone TEXT,
  avatar_url TEXT,
  role TEXT NOT NULL DEFAULT 'customer',
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile" ON profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON profiles FOR INSERT WITH CHECK (auth.uid() = id);
''');
    }
  }
}
