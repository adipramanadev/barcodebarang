# Barcode Barang App

Aplikasi Flutter untuk mengelola data barang menggunakan QR Code dengan dua fitur utama:
1. **Generate QR Code** - Input ID barang untuk menghasilkan QR Code
2. **Scan QR Code** - Scan QR Code untuk mendapatkan informasi barang

## Fitur Utama

### Tab 1: Generate QR Code
- Input ID barang secara manual
- Generate QR Code berdasarkan ID
- Menampilkan informasi barang setelah QR Code dibuat
- Tombol clear untuk reset form

### Tab 2: Scan QR Code  
- Real-time QR Code scanner menggunakan kamera
- Flash control untuk kondisi cahaya kurang
- Flip camera (depan/belakang)
- Auto-fetch data barang setelah scan berhasil
- Tombol reset untuk scan ulang

## Teknologi yang Digunakan

- **Flutter**: Framework UI
- **qr_code_scanner**: Untuk scanning QR Code
- **pretty_qr_code**: Untuk generate QR Code
- **http**: Untuk API calls
- **Material Design**: UI Components

## API Integration

Aplikasi terhubung dengan API backend untuk mengambil data barang:
- Endpoint: `http://31.57.178.179:3535/api_flutter/barang`
- Method: GET dengan parameter ID barang

## Instalasi dan Setup

1. Clone repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run aplikasi:
   ```bash
   flutter run
   ```

## Permissions

### Android
- Camera permission untuk QR scanning
- Internet permission untuk API calls

### iOS  
- Camera permission sudah dikonfigurasi

## Screenshots

### Generate QR Tab
- Input field untuk ID barang
- QR Code hasil generate
- Informasi detail barang

### Scan QR Tab  
- Real-time camera view
- Scanner overlay
- Hasil scan dan data barang

## Developer

Dikembangkan untuk PT Wacana Prima Sentosa
