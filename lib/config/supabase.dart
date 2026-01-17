import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static final SupabaseConfig _instance = SupabaseConfig._internal();
  factory SupabaseConfig() => _instance;
  SupabaseConfig._internal();

  // Replace these with your actual Supabase credentials
  static const String supabaseUrl = 'https://ocbyenleepfnezrqvkiq.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9jYnllbmxlZXBmbmV6cnF2a2lxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg1NjA0NzUsImV4cCI6MjA4NDEzNjQ3NX0.lArqyNgZSAzrfJtMVq3D1mG1Xkwq2gJHLcaTkLTZTZY';

  Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  SupabaseClient get client => Supabase.instance.client;
}

// Create a global instance
final supabaseConfig = SupabaseConfig();