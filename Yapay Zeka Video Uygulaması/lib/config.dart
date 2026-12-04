// Supabase proje bilgileri: Supabase panelinde Project Settings → API (ya da "Connect") ekranından alın.
// İki yol var:
//  1) Aşağıdaki iki değeri doğrudan doldurun, ya da
//  2) flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
// anon (publishable) anahtar uygulamada bulunabilir; service_role anahtarını ASLA buraya koymayın.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://jpbxwsjgkptrmatygspn.supabase.co');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'sb_publishable_ohrocuhBDVo0pSQaWcbJwQ_bMI84gxP');
