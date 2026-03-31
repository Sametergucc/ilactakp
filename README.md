# Sağlık Takip - Flutter Health App

Tam kapsamlı, production-ready, çevrimdışı-first sağlık takip uygulaması.

## Özellikler

| Modül | Açıklama |
|-------|----------|
| 💊 İlaç Takibi | Hatırlatıcılar, doz geçmişi, hap takibi, uyum istatistikleri |
| 🏋️ Antrenman | Özel antrenmanlar, 50+ egzersiz, canlı session timer |
| ⚖️ Vücut Ölçüm | Kilo, boy, BMI, vücut yağı, trend grafikleri |
| 🥗 Beslenme | Öğün kayıt, kalori/makro takibi |
| 💧 Su Takibi | Günlük hedef, animasyonlu progress ring |
| 😴 Uyku | Süre hesaplama, kalite puanı, haftalık grafik |
| ❤️ Sağlık | Tansiyon, nabız, kan şekeri, renk kodlu durum |
| 😊 Ruh Hali | 5 emoji derecelendirme, 30 günlük trend |
| 🤖 AI Asistan | Claude Sonnet ile kişisel sağlık önerileri |

## Kurulum

### Gereksinimler
- Flutter SDK ≥ 3.3.0
- Dart ≥ 3.3.0
- Android Studio veya VS Code
- Android SDK / Xcode (iOS için)

### Adımlar

```bash
# 1. Bağımlılıkları yükle
flutter pub get

# 2. Kod oluştur (Hive adapters zaten dahil, isteğe bağlı)
# flutter pub run build_runner build --delete-conflicting-outputs

# 3. Android'de çalıştır
flutter run -d android

# 4. iOS'ta çalıştır
flutter run -d ios

# 5. Üretim için derle
flutter build apk --release
flutter build ipa --release
```

### AI Özelliği Kurulumu
1. [Anthropic Console](https://console.anthropic.com/)'dan API anahtarı alın
2. Uygulamada Profil → AI Asistan → Anahtar simgesine dokunun
3. API anahtarınızı girin

## Mimari

```
lib/
├── core/                    # Paylaşılan altyapı
│   ├── constants/           # Sabitler ve TypeID'ler
│   ├── database/            # Hive başlatma
│   ├── router/              # GoRouter
│   ├── services/            # Bildirimler
│   ├── theme/               # Material 3 tema
│   ├── utils/               # Yardımcı fonksiyonlar
│   └── widgets/             # Paylaşılan widget'lar
│
└── features/
    ├── medications/         # İlaç takibi
    ├── workout/             # Antrenman
    ├── body_metrics/        # Vücut ölçümleri
    ├── nutrition/           # Beslenme
    ├── water/               # Su takibi
    ├── sleep/               # Uyku
    ├── health_metrics/      # Sağlık metrikleri
    ├── mood/                # Ruh hali
    ├── ai_assistant/        # AI sağlık asistanı
    ├── dashboard/           # Ana sayfa
    ├── onboarding/          # İlk kurulum
    └── profile/             # Profil ve ayarlar
```

## Teknik Stack

- **State Management**: Riverpod
- **Database**: Hive (local NoSQL)
- **Navigation**: GoRouter
- **Charts**: fl_chart
- **Notifications**: flutter_local_notifications
- **AI**: Dio + Claude Sonnet API
- **UI**: Material 3, Google Fonts (Inter), flutter_animate

## Veri Gizliliği

Tüm veriler cihazda yerel olarak Hive ile saklanır. Hiçbir veri sunucuya gönderilmez (AI özelliği hariç - isteğe bağlı).

## Lisans

MIT
