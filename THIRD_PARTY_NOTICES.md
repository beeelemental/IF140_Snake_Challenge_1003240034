# Third-Party Notices

Dokumen ini mencatat dependency aktual dan referensi konseptual yang digunakan
untuk pengembangan Snake Challenge. Tidak ada klaim bahwa source code eksternal
disalin, kecuali apabila telah diverifikasi secara terpisah.

## Dependency Aktual

### audioplayers

- **Purpose:** Memutar efek suara pendek yang dibuat sebagai tone WAV minimal.
- **License:** MIT License
- **Official source:** https://pub.dev/packages/audioplayers
- **Repository:** https://github.com/bluefireteam/audioplayers

### shared_preferences

- **Purpose:** Penyimpanan lokal untuk pengaturan kontrol/suara dan leaderboard.
- **License:** BSD 3-Clause License
- **Official source:** https://pub.dev/packages/shared_preferences
- **Repository:** https://github.com/flutter/packages/tree/main/packages/shared_preferences

## Referensi Konseptual

Referensi berikut digunakan untuk memahami platform dan API; bukan merupakan
source code yang disalin ke proyek.

### Flutter SDK

- **Purpose:** Framework UI dan runtime aplikasi.
- **License:** BSD 3-Clause License
- **Official source:** https://flutter.dev/
- **Repository:** https://github.com/flutter/flutter

### Dart SDK

- **Purpose:** Bahasa pemrograman dan runtime.
- **License:** BSD 3-Clause License
- **Official source:** https://dart.dev/
- **Repository:** https://github.com/dart-lang/sdk

### Android Platform

- **Purpose:** Platform target, Gradle, manifest, dan Android SDK.
- **License:** Apache License 2.0 untuk Android Open Source Project
- **Official source:** https://developer.android.com/
- **Repository:** https://android.googlesource.com/platform/frameworks/base

### Material Design

- **Purpose:** Prinsip visual dan Material widgets yang digunakan oleh Flutter.
- **Official source:** https://m3.material.io/

## Catatan

Versi dependency yang dipakai dicatat pada `pubspec.lock`. Lisensi aktual dari
dependency harus tetap diperiksa pada package yang terpasang sebelum distribusi
formal. Untuk distribusi production, buat juga notice yang mencakup seluruh
transitive dependency yang dibundel ke APK.
