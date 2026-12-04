#!/bin/bash
# Bir kez çalıştırın: Android ve iOS proje klasörlerini oluşturur (lib/ ve assets/ korunur).
set -e
cd "$(dirname "$0")"
flutter create --org com.bunkerdiaries --project-name bunker_diaries --platforms=android,ios .
rm -f test/widget_test.dart   # şablon testi bizim uygulamaya uymuyor
M=android/app/src/main/AndroidManifest.xml
# Yayın (release) sürümünde videoların ve Supabase'in çalışması için internet izni
grep -q 'android.permission.INTERNET' "$M" || perl -0pi -e 's|<application|<uses-permission android:name="android.permission.INTERNET"/>\n    <application|' "$M"
flutter pub get
echo "Hazır. 'flutter run' ile çalıştırın."
