# PadiCare Final

Aplikasi Flutter PadiCare untuk pemeriksaan awal gejala daun padi secara lokal, dengan login Firebase dan pencatatan hasil pemeriksaan ke Cloud Firestore.

## Fitur

- Pemeriksaan daun memakai model TensorFlow Lite yang disertakan di aplikasi.
- Login, pendaftaran Petani/Penyuluh, reset kata sandi, profil, dan logout.
- Petani aktif dapat menyimpan hasil pemeriksaan ke Firestore.
- Penyuluh aktif dapat melihat hingga 100 hasil pemeriksaan terbaru.
- Foto diproses di perangkat dan tidak diunggah ke Firebase.

## Persiapan di laptop Windows

Pasang perangkat berikut sebelum menjalankan aplikasi:

1. **Git** untuk mengambil repo.
2. **Flutter SDK** versi yang menyertakan Dart 3.13.2 atau lebih baru, lalu tambahkan folder `flutter\bin` ke `PATH`.
3. **JDK 17 atau lebih baru**. Pastikan `java -version` berhasil. Jika perlu, atur `JAVA_HOME` ke folder instalasi JDK.
4. **Android SDK Command-line Tools** (Android Studio tidak wajib), termasuk Android SDK Platform 37 dan Android SDK Platform-Tools. Tambahkan folder `platform-tools` ke `PATH` supaya perintah `adb` dapat digunakan.

Cek instalasi Flutter:

```powershell
flutter doctor
flutter --version
java -version
```

Jika SDK Android belum terdeteksi Flutter, atur lokasinya (sesuaikan path dengan laptop):

```powershell
flutter config --android-sdk "$env:LOCALAPPDATA\Android\Sdk"
flutter doctor --android-licenses
```

Terima lisensi Android SDK, lalu cek kembali dengan `flutter doctor`.

## Ambil dan jalankan aplikasi

Jalankan dari PowerShell. Ganti URL repo dengan URL GitHub tempat proyek ini di-push:

```powershell
git clone <URL-REPO>
cd <folder-proyek>  # masuk ke folder yang berisi pubspec.yaml
flutter pub get
```

Untuk menjalankan di HP Android, aktifkan **Developer options** dan **USB debugging** di HP, sambungkan dengan kabel USB, lalu setujui dialog izin debugging di HP. Pastikan perangkat terdeteksi:

```powershell
adb devices
flutter devices
```

Kemudian jalankan aplikasi:

```powershell
flutter run -d <ID-DEVICE>
```

Atau jalankan `flutter run` untuk memilih perangkat yang terdeteksi. Untuk membuat APK debug yang bisa dipasang di HP:

```powershell
flutter build apk --debug
```

File APK ada di `build\app\outputs\flutter-apk\app-debug.apk`.

## Firebase

Aplikasi ini telah dikonfigurasi untuk proyek Firebase `padicare-9f41b` dengan Android package `com.padicare.padicare`. File konfigurasi Android `android/app/google-services.json` dan konfigurasi Dart `lib/firebase_options.dart` disertakan di repo agar teman dapat menjalankan aplikasi terhadap proyek Firebase yang sama.

Pemilik Firebase perlu memastikan layanan **Authentication → Email/Password** aktif dan **Cloud Firestore** telah dibuat. Aturan yang dipakai ada di `firestore.rules`; `firebase.json` menunjuk ke file tersebut. Aturan perlu diterbitkan ke Firebase Console oleh pemilik atau anggota proyek yang memiliki hak deploy. Untuk deploy lewat Firebase CLI:

```powershell
npm install -g firebase-tools
firebase login
firebase deploy --only firestore:rules --project padicare-9f41b
```

Teman yang hanya ingin mencoba aplikasi tidak perlu login ke Firebase CLI atau menjalankan deploy. Namun, mereka perlu internet untuk mendaftar/masuk dan menyinkronkan hasil ke Firebase.

Pendaftaran Petani langsung berstatus aktif. Akun Penyuluh berstatus `pending` sampai diaktifkan oleh pengelola proyek melalui proses admin tepercaya. Jangan memberikan role atau akses admin lewat aplikasi klien.

## Data Firebase

- `users/{uid}`: profil akun (nama, email, telepon, role, status, dan data wilayah/instansi atau luas lahan).
- `examinations/{id}`: UID dan nama/wilayah Petani, label hasil, skor model, status, durasi inferensi, serta waktu pemeriksaan.
- Foto pemeriksaan tidak dikirim ke Firebase.

Aturan di `firestore.rules` mengizinkan pengguna membaca profilnya sendiri, Petani aktif membuat hasil pemeriksaan miliknya, dan Penyuluh aktif membaca hasil pemeriksaan. Data pemeriksaan tidak dapat diubah atau dihapus dari aplikasi.

## Build APK release

```powershell
flutter build apk --release
```

APK akan dibuat di `build\app\outputs\flutter-apk\app-release.apk`. APK release saat ini menggunakan signing debug untuk keperluan uji coba; siapkan signing key terpisah sebelum distribusi publik.

