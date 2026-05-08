// Supabase project configuration constants.
// Replace placeholder values with real credentials from Supabase Dashboard ->
// Project Settings -> API before first run.

/// Your Supabase project URL. Format: https://[project-ref].supabase.co
const String supabaseUrl = 'https://YOUR_PROJECT_REF.supabase.co';

/// Your Supabase anon (public) key from project API settings.
const String supabaseAnonKey = 'YOUR_ANON_KEY_HERE';

/// Deep link scheme used for OAuth and password reset redirects.
/// Must match the scheme configured in AndroidManifest.xml, Info.plist,
/// and Supabase Dashboard -> Auth -> URL Configuration -> Redirect URLs.
const String deepLinkScheme = 'io.supabase.laminitas';
const String deepLinkRedirectUrl = '$deepLinkScheme://auth/callback';
