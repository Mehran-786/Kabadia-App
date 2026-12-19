// The only place where the Supabase settings live.
// Replace both values with the ones from: Supabase Dashboard > Project Settings > API.
// Use the "anon public" key. NEVER put the service_role key in the app.
class AppConfig {
  static const String supabaseUrl = 'https://YOUR-PROJECT-ID.supabase.co';
  static const String supabaseAnonKey = 'YOUR-SUPABASE-ANON-KEY';

  // True once the two values above were replaced.
  static bool get isConfigured =>
      !supabaseUrl.contains('YOUR-PROJECT-ID') &&
      !supabaseAnonKey.contains('YOUR-SUPABASE-ANON-KEY');

  // Name of the Supabase Storage bucket created by supabase/schema.sql.
  static const String photoBucket = 'listing-photos';
}
