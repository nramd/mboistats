# Versi acuan WebView (Baseline Sistem Eksisting)

Branch `dev-v2-webview` menggunakan aplikasi `dev-v2-native` pada commit
`db279236ff1c6147651b821453b2f15e7307dc14` sebagai kerangka aplikasi sekitar,
dengan mekanisme penyajian konten statistik berbasis WebView yang diselaraskan
ke acuan sistem eksisting (`test-upstream-baseline` / `1b54223`) dan laporan
skripsi (Bab 2 dan Bab 4).

## Ruang lingkup

- BRS dan publikasi: viewer global serta pembuka PDF diarahkan ke
  WebView/PDF.js (`3.11.174`) via server loopback `127.0.0.1` tanpa disk cache
  lokal (`pdf_cache_*.pdf` telah dihapus). Setiap pembukaan dokumen mengunduh
  bytes PDF langsung dari jaringan, dengan resolusi ulang tautan `?f=` melalui
  WebAPI BPS saat token kedaluwarsa.
- Infografis: viewer utama memakai citra HTML dalam WebView (`<img>` dengan
  zoom/pan browser) tanpa penyimpanan disk cache persisten.
- Grafik dan tabel: 31 halaman sektoral diarahkan ke WebView. Sebanyak 30 aset
  HTML mengambil data langsung secara sinkron ke `https://webapi.bps.go.id`
  memakai `assets/web/bps_th_loader.js` (tanpa cache JSON lokal) serta
  merender grafik `ApexCharts` dari CDN dan tabel HTML; Deteksi Dini Inflasi
  memuat URL layanan web BPS secara langsung.
- Login, profil, personalisasi, rekomendasi, pencarian, daftar konten, dan tema
  tetap dipertahankan dari `dev-v2-native` sesuai penjelasan Subbab 4.1.1.
- Daftar konten (`fetchLiveContentList`) dan resolusi tautan media
  (`resolveFreshMediaUrls`) pada `BpsApiService` menembak langsung ke WebAPI
  BPS tanpa cache in-memory maupun disk cache.
- Berkas dan dependensi viewer Native v2 (`bps_native_data_page.dart`,
  `perekonomian_lpe_native.dart`, `syncfusion_flutter_pdfviewer`, `fl_chart`)
  telah dihapus dari branch ini.

## Adaptasi minimum WebAPI BPS

Server WebAPI BPS saat ini menolak rentang `/th/1:` (HTTP 400, batas maksimal
3 tahun per panggilan) dan memberlakukan masa berlaku token `?f=` pada URL
media. Oleh karena itu, `assets/web/bps_th_loader.js` melakukan chunking
permintaan $\le 3$ tahun langsung ke `webapi.bps.go.id` dengan rekonstruksi
urutan matriks `datacontent` asli (`vervar -> turvar -> tahun -> turtahun`),
sementara `GlobalPDFViewer` dan `GlobalImageViewer` tetap menyediakan fallback
resolusi URL segar tanpa cache agar demo langsung dapat berjalan.

## Instrumentasi dan validasi

Jalankan dari checkout branch ini:

```sh
flutter pub get
flutter analyze
flutter test
node tool/test_webview_pdf.cjs
```
