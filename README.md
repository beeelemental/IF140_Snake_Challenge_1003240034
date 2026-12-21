# Snake Challenge

Snake Challenge adalah game arcade 2D berorientasi portrait yang dikembangkan
sebagai proyek akademik mata kuliah IF140 - Pemrograman Game Mobile.

## Identitas

- **Nama:** Budi Slamet Riyadi
- **NIM:** 1003240034
- **Kursus:** IF140 - Pemrograman Game Mobile
- **Checkpoint:** Sessions 10-13

## Teknologi

- Flutter
- Dart
- Material widgets
- Native `Navigator`
- StatefulWidget dan StatelessWidget
- `Timer.periodic` untuk pergerakan game
- `shared_preferences` untuk penyimpanan lokal
- `audioplayers` untuk efek suara

Tidak digunakan Flame Engine, Firebase, backend, state-management package,
external UI library, atau external font.

## Fitur Utama

- Splash screen modern dengan animasi masuk.
- Main menu bergaya Modern Neon Arcade.
- Pemilihan level Easy, Medium, dan Hard.
- Arena grid 2D responsif dengan ular dan makanan acak.
- Deteksi tabrakan dinding dan tubuh ular.
- Penolakan putaran 180 derajat.
- Maksimal satu perubahan arah per tick.
- Pause, restart, game over, dan result screen.
- Nama pemain dan penyimpanan skor lokal.
- Leaderboard Top 10 dengan pengurutan skor menurun.
- Pengaturan kontrol dan suara yang tersimpan lokal.
- Efek suara untuk makan, game over, dan interaksi tombol.

## Konfigurasi Difficulty

| Level | Interval Gerakan | Pengali Skor |
| --- | --- | --- |
| Easy | 350 ms | 1.0x |
| Medium | 250 ms | 1.25x |
| Hard | 150 ms | 1.5x |

Skor disimpan sebagai integer dengan rumus:

```text
score = round(foodEaten * 10 * difficulty.scoreMultiplier)
```

Contoh Medium:

- 1 makanan: 13 poin
- 2 makanan: 25 poin
- 3 makanan: 38 poin
- 4 makanan: 50 poin

## Kontrol

Pengguna dapat memilih salah satu mode kontrol:

- **Gesture Swipe:** geser arena ke atas, bawah, kiri, atau kanan.
- **Directional Buttons:** gunakan tombol arah berukuran besar.

Mode kontrol disimpan secara lokal dan diterapkan pada gameplay.

## Leaderboard Lokal

Leaderboard menyimpan:

- Nama pemain
- Skor
- Difficulty
- Tanggal dan waktu

Data disimpan melalui `shared_preferences`, diurutkan dari skor tertinggi,
dan dibatasi maksimal 10 entri. Data invalid ditangani dengan aman.

## Suara

Efek suara dibuat sebagai tone WAV minimal secara runtime dan diputar melalui
`audioplayers`. Suara dapat dinyalakan atau dimatikan dari Pengaturan.

Tidak ada background music atau penggunaan vibration sebagai pengganti audio.

## Struktur Proyek

```text
lib/
  app.dart
  app_theme.dart
  main.dart
  game/
    direction.dart
    game_controller.dart
  models/
    controller_mode.dart
    difficulty.dart
    game_state.dart
    leaderboard_entry.dart
    settings_preferences.dart
  screens/
    splash_screen.dart
    main_menu_screen.dart
    level_selection_screen.dart
    gameplay_screen.dart
    result_screen.dart
    settings_screen.dart
    leaderboard_screen.dart
  services/
    leaderboard_service.dart
    settings_service.dart
    sound_service.dart

test/
  direction_test.dart
  game_controller_test.dart
  leaderboard_service_test.dart
  settings_service_test.dart
  widget_test.dart
```

## Persyaratan

- Flutter SDK yang mendukung Dart SDK `^3.11.5`
- Android SDK
- Android Studio atau JDK yang kompatibel
- Android emulator atau perangkat Android

## Setup

1. Pastikan Flutter dan Android SDK sudah tersedia.
2. Buka terminal pada direktori proyek.
3. Jalankan:

```powershell
flutter pub get
```

4. Verifikasi environment:

```powershell
flutter doctor
```

## Menjalankan Aplikasi

```powershell
flutter run
```

Untuk emulator Android:

```powershell
flutter emulators
flutter emulators --launch <emulator_id>
flutter run
```

## Menjalankan Tes

Format source:

```powershell
dart format lib test
```

Analisis statik:

```powershell
flutter analyze
```

Tes unit dan widget:

```powershell
flutter test
```

## Membuat APK

Untuk academic submission, periksa konfigurasi signing yang tersedia sebelum
melakukan build. APK release saat ini menggunakan konfigurasi debug signing
yang terdapat pada proyek.

```powershell
flutter build apk --release
```

APK hasil build biasanya berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Dokumen ini tidak menyatakan bahwa proyek sudah siap untuk distribusi
production atau Google Play.

## Batasan

- Tidak ada leaderboard online atau sinkronisasi backend.
- Tidak ada gameplay multiplayer.
- Tidak ada persistence leaderboard lintas perangkat.
- Tidak ada background music.
- Pengaturan, leaderboard, dan result screen merupakan fitur lokal.
- Emulator UAT tidak dijamin oleh dokumentasi ini; hasil UAT harus dicatat
  secara terpisah apabila dibutuhkan untuk submission.

## Atribusi Open-Source

Informasi dependency dan referensi open-source tercantum pada
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Tidak ada klaim bahwa source code eksternal disalin; implementasi proyek
dibangun menggunakan Flutter/Dart primitives dan API package yang tercatat.
