# PKLin Mobile

Aplikasi mobile Flutter untuk sistem **PKLin** — digunakan oleh siswa dan guru pembimbing dalam proses presensi dan monitoring Praktik Kerja Lapangan.

## Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Provider + ChangeNotifier
- **HTTP Client**: Dio (multipart support)
- **Auth Storage**: flutter_secure_storage
- **Camera**: camera package
- **GPS**: geolocator package
- **Fonts**: Google Fonts

## Cara Menjalankan Lokal

### 1. Prasyarat

- Flutter SDK ≥ 3.0.0 (`flutter --version`)
- Android Studio / VS Code dengan Flutter extension
- Emulator Android atau perangkat fisik (Android ≥ 7.0 / API 24)
- Backend API berjalan dan dapat diakses dari perangkat/emulator

### 2. Clone & Install

```bash
git clone https://github.com/ALIFKA-HUB/pklin-mobile.git
cd pklin-mobile
flutter pub get
```

### 3. Konfigurasi API URL

Buka file `lib/utils/constants.dart` dan sesuaikan URL backend:

```dart
// Untuk emulator Android (akses localhost PC)
static const String baseUrl = 'http://10.0.2.2:8000/api';

// Untuk perangkat fisik (gunakan IP lokal PC)
static const String baseUrl = 'http://192.168.x.x:8000/api';
```

### 4. Jalankan Aplikasi

```bash
# Cek perangkat yang tersedia
flutter devices

# Jalankan di perangkat/emulator
flutter run

# Build APK debug
flutter build apk --debug
```

---

## Fitur Aplikasi

### Role: Siswa
| Fitur | Deskripsi |
|-------|-----------|
| Login | Masuk menggunakan NISN + password |
| Dashboard | Status absensi hari ini, statistik kehadiran, aksi cepat |
| Clock In | Ambil foto selfie + validasi GPS radius, kirim ke backend |
| Clock Out | Isi jurnal harian (min. 10 karakter) + foto aktivitas |
| Riwayat | Daftar absensi bulanan dengan filter bulan + badge status |
| Detail Jurnal | Lihat detail lengkap satu entri jurnal termasuk catatan guru |
| Profil | Data diri siswa, info industri & guru pembimbing |

### Role: Guru
| Fitur | Deskripsi |
|-------|-----------|
| Login | Masuk menggunakan NIP + password |
| Dashboard | Daftar siswa bimbingan + statistik |
| Jurnal Siswa | Lihat semua jurnal per siswa bimbingan |
| Validasi | Setujui / Tolak jurnal dengan dialog konfirmasi & alasan penolakan |
| Profil | Data diri guru |

---

## Izin (Permissions) yang Dibutuhkan

| Izin | Kegunaan |
|------|----------|
| `CAMERA` | Mengambil foto absensi & jurnal |
| `ACCESS_FINE_LOCATION` | Validasi koordinat GPS saat clock-in |
| `ACCESS_COARSE_LOCATION` | Fallback GPS kasar |
| `INTERNET` | Komunikasi dengan backend API |

---

## Kredensial Default (Seed)

| Role | NISN / NIP | Password |
|------|------------|----------|
| Siswa | `0022334455` | `120506455` |
| Guru | `1112223334` | `150880334` |

> Password format siswa: `DDMMYY` + 3 digit terakhir NISN  
> Password format guru: `DDMMYY` + 3 digit terakhir NIP

---

## Struktur Folder

```
lib/
├── main.dart                   # Entry point + Provider setup
├── utils/
│   ├── constants.dart          # Base URL, warna, konstanta
│   └── theme.dart              # Material ThemeData
├── services/
│   ├── auth_service.dart       # Login, logout, token
│   ├── siswa_service.dart      # API calls domain siswa
│   ├── guru_service.dart       # API calls domain guru
│   └── location_service.dart  # GPS service
├── viewmodels/
│   ├── auth_viewmodel.dart
│   ├── siswa_viewmodel.dart
│   └── guru_viewmodel.dart
└── views/
    ├── auth/                   # Login screen
    ├── siswa/                  # Semua layar siswa
    │   ├── tabs/               # Home, Riwayat, Profil tabs
    │   ├── clock_in_view.dart
    │   ├── clock_out_view.dart
    │   ├── camera_view.dart
    │   └── detail_jurnal_view.dart
    └── guru/                   # Semua layar guru
        ├── tabs/               # Home, Profil tabs
        ├── jurnal_siswa_view.dart
        └── detail_validasi_view.dart
```
