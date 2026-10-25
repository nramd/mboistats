# Versi acuan WebView

Branch `dev-v2-webview` menggunakan aplikasi `dev-v2-native` pada commit
`db279236ff1c6147651b821453b2f15e7307dc14` sebagai dasar. Pendekatan viewer
diadaptasi dari `test-upstream-baseline` pada commit
`74f7ea739c179b67f64ca7fe04bd0bfc2d7f3b26`.

## Ruang lingkup

- BRS dan publikasi: viewer global serta pembuka PDF lama diarahkan ke
  WebView/PDF.js. UI unduhan, metadata aktivitas, dan cache berkas PDF tetap
  menggunakan kode dasar aplikasi terbaru.
- Infografis: viewer utama dan pembuka dari daftar lama memakai citra HTML
  dalam WebView dengan zoom/pan browser. Thumbnail kartu tetap widget gambar.
- Grafik dan tabel: 31 halaman sektoral diarahkan ke WebView. Sebanyak 30
  aset HTML disalin dari branch pengujian; Deteksi Dini Inflasi memakai URL
  layanan yang sama dengan branch pengujian. Grafik dan tabel dapat tampil
  bersama pada satu halaman.
- Login, profil, personalisasi, rekomendasi, pencarian, daftar konten, tema,
  dan layanan aplikasi tetap berasal dari `dev-v2-native`.

## Perbedaan dari percobaan upstream

Viewer PDF memakai PDF.js 3.11.174, server loopback, dan kanvas HTML seperti
pendekatan sebelumnya. Navigasi sekarang menjangkau seluruh halaman melalui
tombol sebelumnya/berikutnya dan input nomor halaman. Satu halaman dirender
pada satu kanvas dengan skala 1,5; batas 15 halaman dihapus. Karena strategi
rendering, cache, dan aplikasi dasarnya berbeda, angka pengujian lama tidak
merepresentasikan branch ini.

PDF.js dan worker masih dimuat melalui CDN. HTML sektoral masih menggunakan
CDN/API BPS dari sumber pengujian. Cabang ini memerlukan jaringan dan belum
menjamin penyajian seluruh format secara offline. Cache PDF mengikuti kode
dasar; infografis memakai cache browser. Kode komponen native yang tidak
dirutekan tetap disimpan sebagai bagian dari kode dasar.

## Instrumentasi dan validasi

Log `[WEBVIEW-REFERENCE]` mencatat callback halaman dan kesiapan konten.
Untuk PDF, stopwatch viewer dimulai sesudah berkas disiapkan oleh loader
global, sehingga tidak mencakup unduhan/cache lookup maupun navigasi awal.
Sinyal PDF berasal dari penyelesaian render promise; citra berasal dari
`onload`; halaman sektoral memakai `onPageFinished`. Sinyal ini belum
dikalibrasi terhadap presentasi piksel dan bukan hasil benchmark penelitian.

Jalankan dari checkout branch ini:

```sh
flutter pub get
flutter analyze
flutter test
node tool/test_webview_pdf.cjs
flutter build apk --profile
```

Pemeriksaan perangkat yang masih diperlukan: buka PDF dari BRS, publikasi,
pencarian, favorit dan rekomendasi; navigasikan publikasi sampai halaman
terakhir; uji zoom/pan infografis; periksa nilai grafik dan tabel pada setiap
sektor; periksa kegagalan jaringan, tombol kembali dan unduhan. Simpan commit,
checksum APK, dataset, versi WebView, kondisi cache/jaringan dan log untuk
pengamatan pendahuluan baru. Belum ada hasil pengukuran A06/A52s untuk branch ini.

Validasi integrasi pada 26 Oktober 2026: `flutter test` lulus (dua pengujian
URL viewer dan satu placeholder bawaan), pengujian JavaScript navigasi PDF
lulus, dan APK profile berhasil dibangun. Analisis statis tidak menemukan
error, tetapi tetap melaporkan 230 warning/info pada proyek; status lint
keseluruhan belum bersih. Pemeriksaan rute memastikan 31 halaman sektoral
memakai WebView dan 30 aset HTML cocok dengan commit sumber.
