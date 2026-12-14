# ResepKu UAS

ResepKu adalah aplikasi Flutter untuk mencari resep makanan melalui TheMealDB. Versi UAS melanjutkan aplikasi UTS dengan dua halaman yang menghubungkan resep dengan persiapan memasak.

## Fitur

- Rekomendasi, pencarian nama resep, filter kategori, dan resep acak.
- Detail resep dengan gambar, kategori, asal, bahan, takaran, dan cara memasak.
- **Favorit** menyimpan resep dari halaman detail. Buka ikon hati di beranda untuk melihat, membuka kembali, atau menghapus resep tersimpan. Nama, bahan, dan instruksi favorit dapat dibaca dari salinan lokal saat offline. Gambar bergantung pada koneksi dan cache.
- **Daftar Belanja** menyalin bahan beserta takaran dari detail resep. Buka ikon keranjang di beranda untuk mencentang atau menghapus bahan. Setiap resep mempunyai kelompok sendiri. Menambahkan resep yang sama lagi tidak menggandakan bahan yang masih ada.

Favorit, bahan, dan status centang disimpan melalui SharedPreferences. Katalog dan pencarian tetap menggunakan TheMealDB.

## Teknologi

- Flutter dan Dart 3.13.2 atau yang kompatibel dengan batas SDK di pubspec.yaml.
- Package http untuk HTTP GET ke TheMealDB V1 dengan kunci pengembangan 1.
- Package shared_preferences untuk menyimpan Favorit dan Daftar Belanja dalam format JSON.
- flutter_test untuk pengujian widget dengan data resep dan penyimpanan uji.

## Menjalankan

Siapkan Flutter SDK dan perangkat Android API 24+ atau Chrome. Dari folder proyek, jalankan:

```sh
flutter pub get
flutter devices
flutter run
```

Untuk memilih Chrome, gunakan `flutter run -d chrome`. Internet diperlukan untuk membuka katalog TheMealDB. Dari detail resep, tekan **Simpan favorit** dan **Tambah bahan**, lalu gunakan ikon di beranda untuk membuka masing-masing daftar.

## Pemeriksaan

```sh
flutter analyze
flutter test
flutter build apk --release
```

## Struktur

- `lib/view/` memuat Beranda, Detail Resep, Favorit, dan Daftar Belanja.
- `lib/viewmodel/fetchmeal.dart` memuat akses TheMealDB dan pemeriksaan respons HTTP.
- `lib/viewmodel/recipe_lists_store.dart` menangani pembacaan dan penyimpanan lokal.
- `lib/model/` memuat model resep, daftar lokal, dan item belanja.
- `test/` memuat skenario regresi dan integrasi widget.

Pengembangan UAS Pemrograman Mobile oleh Pandhu Syach Aryanto, Praktikum C.
