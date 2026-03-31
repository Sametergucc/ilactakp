# Aktif Bağlam

## Mevcut Çalışma Durumu
Proje dosyaları oluşturuldu. Flutter kurulu değil, tüm dosyalar manuel oluşturuldu.

## Tamamlanan Dosyalar
- `pubspec.yaml` - tüm bağımlılıklar
- `lib/main.dart` - uygulama girişi, Hive/Notification init
- `lib/app.dart` - MaterialApp.router, tema yönetimi
- `lib/core/` - theme, router, constants, database, widgets, utils, services
- `lib/features/onboarding/` - karşılama ekranı
- `lib/features/dashboard/` - ana sayfa özet kartları
- `lib/features/medications/` - ilaç takibi (tam)
- `lib/features/workout/` - antrenman takibi (tam)
- `lib/features/body_metrics/` - vücut ölçümleri
- `lib/features/nutrition/` - beslenme takibi
- `lib/features/water/` - su takibi
- `lib/features/sleep/` - uyku takibi
- `lib/features/health_metrics/` - sağlık metrikleri
- `lib/features/mood/` - ruh hali takibi
- `lib/features/ai_assistant/` - Claude API entegrasyonu
- `lib/features/profile/` - profil ve ayarlar
- `android/` - Android konfigürasyonu
- `ios/Runner/Info.plist` - iOS konfigürasyonu
- `analysis_options.yaml` - lint kuralları

## Önemli Kararlar
- Hive adapter'ları `.g.dart` dosyalarına manuel yazıldı (build_runner olmadan)
- Tüm provider'lar Riverpod StateNotifier/FutureProvider kullanıyor
- Türkçe UI metinleri kullanıldı
- Flutter kurulu olmadığından `flutter create` kullanılamadı

## Sonraki Adımlar
1. Flutter kurulumunu tamamla
2. `flutter pub get` çalıştır
3. Android/iOS için ek konfigürasyon gerekebilir (key-value store, drawables)
4. Test dosyaları ekle
