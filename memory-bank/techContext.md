# Teknik Bağlam

## Teknoloji Stack

### Flutter / Dart
- Flutter: latest stable (>=3.3.0)
- Dart: >=3.3.0 <4.0.0

### State Management
- `flutter_riverpod: ^2.6.1`
- StateNotifier için `StateNotifierProvider`
- Async işlemler için `FutureProvider`, `AsyncValue`

### Veritabanı
- `hive: ^2.2.3` + `hive_flutter: ^1.1.0`
- Her feature için ayrı Box
- Adapter'lar manuel `.g.dart` dosyalarına yazıldı
- TypeId'ler AppConstants'ta merkezi yönetiliyor

### Navigasyon
- `go_router: ^14.8.1`
- ShellRoute ile bottom NavigationBar
- Nested routes (feature içi sayfalar)

### Bildirimler
- `flutter_local_notifications: ^18.0.1`
- `timezone: ^0.9.4`
- Android: Exact Alarm, Boot Receiver
- iOS: DarwinNotificationDetails

### AI Entegrasyonu
- `dio: ^5.8.0+1` ile HTTP çağrıları
- Model: `claude-sonnet-4-20250514`
- Endpoint: `https://api.anthropic.com/v1/messages`
- API key SharedPreferences'ta saklanır

### Charts
- `fl_chart: ^0.69.0`
- LineChart (uyku, ruh hali, egzersiz ilerleme, vücut ölçüm)
- PieChart (makro dağılımı)

### UI
- `percent_indicator: ^4.2.3` - dairesel progress
- `flutter_animate: ^4.5.2` - animasyonlar
- `google_fonts: ^6.2.1` - Inter font

## Geliştirme Ortamı
- OS: Windows 10/11
- Shell: PowerShell
- Flutter: Kurulu değil (dosyalar manuel oluşturuldu)
- IDE: Cursor

## Önemli Notlar
- `&&` yerine `;` kullan PowerShell'de
- Hive adapter'lar manuel yazıldı, `build_runner` çalıştırılmadı
- `flutter create` yerine tüm dosyalar elle oluşturuldu
