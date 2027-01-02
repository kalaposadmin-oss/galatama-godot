# Catatan Performa GALATAMA v0.0.3

## Gejala yang ditangani

- Frame tersendat setelah sentak ikan muncul.
- Gerak air tampak lambat/patah pada HP kelas biasa.
- Kunjungan pertama ke preview web memerlukan waktu untuk mengunduh dan menyiapkan Godot Web.

## Perubahan implementasi

- Simulasi gameplay masih berjalan dalam `_physics_process` pada 60 Hz.
- Pembuatan ulang mesh joran, guide, senar, ikan dan HUD dipanggil dari `_process`, jadi maksimal sekali per frame render, tidak sekali per setiap physics tick saat engine mengejar waktu.
- Resolusi SubViewport kamera inset menjadi 320×180, tanpa MSAA, dan digambar satu kali tiap sekitar 0,083 detik (sekitar 12 Hz) ketika aktif. Saat tidak diperlukan, renderer inset dimatikan.
- Sampel kurva joran/senar dan sisi penampang tabung dikurangi.
- Shader air memakai dua gelombang utama, mengurangi detail spekular dan riak; refleksi, arus, riak kambangan, wake ikan, dan transparansi masih tersedia.
- MSAA renderer utama dimatikan. Web preset tetap satu thread, sesuai kebutuhan kompatibilitas preview saat ini.
- Progressive Web App aktif agar build tersimpan di browser setelah muatan pertama dan dapat dibuka lagi saat offline bila cache browser masih tersedia.

## Pemeriksaan yang dilakukan

- Import project Godot 4.8 headless.
- Mulai scene latihan secara headless dan memeriksa log awal.
- Ekspor Web dan GitHub Actions Pages menjadi pemeriksaan berikutnya sebelum rilis preview.

## Batas pengukuran

Lingkungan ini tidak menyediakan perangkat Android fisik dengan GPU browser. Tidak ada angka FPS, suhu, atau ukuran jeda pada HP yang boleh diklaim sebagai hasil pengukuran. PWA membantu kunjungan berikutnya setelah cache terisi; muatan pertama masih harus mengunduh WebAssembly dan aset. FPS Web juga dipengaruhi CPU/GPU, browser, suhu, resolusi layar dan kondisi perangkat.

## Playtest HP yang harus dicatat tim

1. Buka URL sekali melalui Wi-Fi dan catat waktu sampai scene siap.
2. Reload saat online dan catat waktu kedua.
3. Mainkan sampai sentak tiga kali; catat frame drop atau input yang tidak langsung diterima.
4. Saat ikan fight, amati riak, kamera inset, joran dan senar selama sedikitnya satu menit.
5. Ulangi pada HP Android kelas rendah dan menengah, serta catat tipe perangkat, versi browser, FPS jika tersedia, dan suhu/thermal throttling.
6. Pastikan build yang sama tetap bisa dibuka setelah reload offline apabila service worker sudah selesai memasang cache.


## Checkpoint v0.0.7 — respons sentak dan render pertarungan

Tanggal: 1 Januari 2027 (WIB)

### Perilaku yang dikunci
- Sentakan diterima langsung pada event tekan ketika fase gigitan aktif; tidak menunggu event lepas.
- Sesaat sesudah sentak, simulasi berubah ke fase fight dan ikan 3D ditampilkan pada update visual berikutnya.
- Di web/HP, kamera inset mempertahankan gambar kambangan satu tick saat fase berubah dari gigitan ke fight. Inset lalu kembali refresh berkala. Tujuannya menghindari dua kamera dirender pada frame sentakan yang sama.
- Tidak menunda input sentak, tidak mengubah fase simulasi, aturan gigitan, kekuatan ikan, tegangan senar, atau kontrol pemain.

### Persiapan aset sebelum gigitan
Saat startup web, model ikan yang benar-benar dipakai permainan dan kamera inset dirender satu kali pada posisi tersembunyi di bawah dasar kolam. Objek ikan disembunyikan lagi setelah frame render. Warmup ini memakai objek/material sebenarnya, bukan instans preview terpisah. Input dan simulasi menunggu warmup selesai; menu tetap memakai alur yang sama.

### Optimasi geometri tali dan joran
training.gd menyimpan cache indeks tabung berdasarkan jumlah titik dan sisi, serta cache koordinat lingkaran untuk tiap jumlah sisi. Buffer vertex dan normal dialokasikan berukuran tetap untuk setiap update; tidak membangun array indeks baru per segmen dan tidak menghitung ulang sin/cos lingkaran setiap frame. Geometri visual tetap menghasilkan bentuk tali, leader, feed, dan lengkung joran yang sama.

### Setelan proyek yang perlu dipertahankan
- Godot 4.8, Web dengan renderer Compatibility / GL Compatibility.
- Resolusi desain 1280×720; stretch canvas_items dengan aspect expand.
- Web HP memakai scaling 3D 0,55 tetap, tanpa mengubah ukuran/layout HUD.
- Viewport inset 240×135 pada HP, 320×180 di desktop; MSAA off.
- Simulasi physics tetap 60 tick/detik. Refresh geometri visual dibatasi 30 Hz pada HP dan 60 Hz desktop.
- Fullscreen HP muncul sebelum permainan dimulai, lalu tombol disembunyikan setelah fullscreen aktif; pengguna dapat mengakses kontrol jeda di dalam permainan.

### Verifikasi
- Godot 4.8 headless mengimpor project dan membuka scene tanpa error.
- Uji otomatis lokal menjalankan empat pola ikan: setiap sentak langsung masuk fight, fish node menjadi terlihat, inset dijadwalkan kembali pada tick visual berikutnya, dan mesh joran/senar memiliki permukaan/index yang valid.
- GitHub Actions workflow “Godot Web Preview”: export sukses dan deploy GitHub Pages sukses untuk checkpoint ini.
- Uji GPU/fps di perangkat HP nyata tetap perlu dicatat oleh pemain; uji headless bukan pengukuran performa GPU.

### Batas perubahan
Gameplay, visual, layout layar, kontrol sentak, dan kontrol fullscreen tidak diubah. Jika perubahan berikutnya mengubah warmup, cadence inset, resolusi, physics, atau fullscreen, perbarui dokumen ini dan nomor versi.


## Checkpoint v0.0.8 — haptic feedback

### Getar dan timing
- Getar otomatis aktif secara default pada perangkat Android yang mendukungnya.
- Ketika ikan mencicipi umpan, game memberi pulsa singkat pada waktu gerak kecil kambangan yang disimulasikan. Setiap pusat gigitan hanya memberi satu pulsa.
- Saat tanda gigitan mantap dimulai, browser menerima pola dua pulsa singkat untuk membedakannya dari getar kecil.
- Setelah sentakan berhasil mengaitkan ikan, ada pulsa konfirmasi. Sentakan gagal tidak memberi pulsa kait.
- Getar dapat dimatikan/dinyalakan dari menu jeda. Pilih GETAR untuk mengubah status; LANJUT atau ESC kembali ke permainan.
- Di Android native, implementasi memakai haptic OS. Di web, implementasi mencoba Browser Vibration API dan memeriksa keberadaannya. Browser/HP dapat menolak atau tidak mendukung getar; permainan tetap berjalan tanpa error dan tanpa menjadikan getar satu-satunya penanda gigitan.
- Desktop tanpa dukungan getar tidak melakukan apa-apa.

### Cakupan teknis
Perubahan hanya menambah umpan balik getar dan satu kontrol GETAR dalam panel jeda. Tidak mengubah fisika kambangan, jendela sentak, perilaku ikan, kontrol utama, tata letak bermain, atau setelan performa v0.0.7. Nomor versi proyek: v0.0.8.

### Verifikasi
Project diimpor dan scene dibuka memakai Godot 4.8 headless tanpa error parser. Getar fisik perlu dicoba pada HP Android/browser nyata karena headless tidak memiliki motor haptic; dukungan Browser Vibration API bervariasi menurut browser dan perangkat.

## Catatan perbaikan frame pacing dan fullscreen — 2 Januari 2027

- Dynamic mesh joran, guide, senar, dan leader memakai ulang resource `ArrayMesh`; permukaan geometri diperbarui di resource yang sama, bukan membuat resource mesh baru setiap visual update.
- Simulasi dan input tetap 60 Hz. Update geometri dibatasi 60 Hz desktop dan 30 Hz mobile pada semua fase, termasuk kedutan dan gigitan. Pergantian fase tetap langsung memicu refresh visual.
- HP memakai resolusi internal 3D tetap 0,55. Pengaturan tetap ini menghindari pergantian skala 0,55/0,70 yang dapat membuat frame pacing berubah saat browser mengukur FPS.
- Web preview memakai runtime Godot yang disalin dari build galeri, jadi tombol fullscreen dipasang eksplisit ke HTML preview selain preset ekspor. Tombol tetap terlihat jika browser menolak Fullscreen API; ia menghilang setelah fullscreen terkonfirmasi dan kembali saat fullscreen ditutup.
- Tes `check_visual_pacing.gd` memeriksa resource mesh tetap sama dan cadence visual pada fase bite/taste/fight. Tes ini tidak mengukur FPS atau GPU perangkat fisik.
- Hasil HP harus diverifikasi lagi lewat preview. Pengujian lokal headless hanya membuktikan perilaku cadence dan resource, bukan kelancaran GPU browser.
