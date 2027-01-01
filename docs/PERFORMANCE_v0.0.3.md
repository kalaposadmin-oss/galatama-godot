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
