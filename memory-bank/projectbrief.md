# Sağlık Takip Uygulaması - Proje Özeti

## Proje Adı
ilactakp (Sağlık Takip)

## Amaç
Flutter ile geliştirilen, Android ve iOS için tam kapsamlı, production-ready, çevrimdışı-first sağlık takip uygulaması.

## Temel Gereksinimler
- Flutter (latest stable) + Dart, tam olarak yazılmış
- State management: Riverpod
- Local database: Hive (NoSQL)
- Navigation: GoRouter
- Charts: fl_chart
- Notifications: flutter_local_notifications
- AI: Claude Sonnet API (Anthropic)

## Özellikler
1. **İlaç Takibi** - Hatırlatıcılar, doz geçmişi, hap takibi
2. **Antrenman Takibi** - Özel antrenmanlar, set/tekrar/ağırlık, 50+ egzersiz
3. **Vücut Ölçümleri** - Kilo, BMI, yağ oranı, trendler
4. **Beslenme Takibi** - Öğün kayıt, kalori/makro takibi
5. **Su Takibi** - Günlük hedef, animasyonlu ilerleme
6. **Uyku Takibi** - Süre, kalite puanı, haftalık grafik
7. **Sağlık Metrikleri** - Tansiyon, nabız, kan şekeri
8. **Ruh Hali Takibi** - 5 emoji, trend grafiği
9. **AI Sağlık Asistanı** - Claude API entegrasyonu, sohbet

## Mimari
Clean Architecture:
- `/lib/features/{feature}/data/` → modeller, repository
- `/lib/features/{feature}/domain/` → entity, use case
- `/lib/features/{feature}/presentation/` → screen, widget, provider
- `/lib/core/` → theme, router, constants, widgets, utils, services
