# GALATAMA — Optimasi loading Galeri Ikan (Godot 4.8)
Baseline branch `codex/architecture-refactor`: `804f72ca5c31c74639d843682232edc91f569f23`.

## Audit
Build galeri sebelumnya sudah terisolasi, bukan export seluruh game. Daftar export mencakup 3 tekstur, 3 script galeri, 1 shader, 1 scene serta metadata Godot. PCK 3.942.864 byte; WASM asli 32.012.415 byte dan gzip 9.519.862 byte. Mesin merupakan beban unduhan terbesar. Penyebab loading macet pada perangkat pengguna belum terisolasi; tidak ada bukti bahwa ukuran PCK saja penyebabnya.

## Build ulang
```sh
python3 tools/build_fish_gallery.py /path/ke/direktori-kosong --godot godot
```
Runner menggunakan Godot 4.8 dan Web export template release yang terpasang. Hanya allowlist 7 resource utama disalin ke proyek sementara; project config dari sumber diatur untuk scene galeri dan emulasi touch. PWA dan overlay fullscreen gameplay tidak ikut. Tekstur diimpor ulang dengan batas 1280 piksel, kompresi lossy 0,84 dan mipmap. Berkas tekstur asli serta konfigurasi project utama tidak diubah. UV tetap dibagi dengan dimensi plate asal. Mesh tiga spesies dibake menjadi ArrayMesh terkompresi di proyek sementara; factory memuat mesh tersebut saat tersedia dan menghitung mesh secara prosedural di editor saat tidak tersedia. Cache mesh digunakan ulang; tekstur dimuat saat spesies dipilih. Segitiga, profil, pose, dan shader dipertahankan.

Paket output memakai gzip WASM yang didekode menjadi payload valid; loader memeriksa status HTTP, panjang, magic bytes, dan batas tunggu 90 detik, lalu menampilkan error alih-alih spinner tanpa batas. Hal ini tidak membuktikan bahwa browser perangkat pengguna sudah bebas lag. Build manifest mencatat ukuran dan allowlist.

## Hasil
- Import proyek penuh dan proyek isolasi: lulus.
- Parser dan runtime headless: lulus.
- Tes 45 konfigurasi ikan pada proyek penuh dan terisolasi: 0 gagal. Test isolasi menggunakan batas tekstur 1000–1280 px sesuai budget.
- Tes 18 konfigurasi tackle di proyek penuh: 0 gagal.
- Web export release: lulus. PCK 1.036.424 byte (−73,7%); WASM gzip tetap 9.519.862 byte.
- Browser preview lokal berhasil membuka HTML tetapi melaporkan WebGL2 tidak tersedia. Render aktual belum dapat diverifikasi. Jangan menganggap build lulus uji visual atau HP; jangan terbitkan preview sebagai build yang telah lulus.
- Perubahan tidak menyentuh scene latihan, simulasi, aturan gameplay, main, atau production.

## Verifikasi berikutnya
Gunakan browser yang memiliki WebGL2; pastikan galeri benar-benar muncul, ketiga ikan dapat dipilih, gestur, mode dan ukuran berfungsi. Ukur cold load dan warm load pada HP dan desktop. Publikasi preview hanya setelah lulus.

Uji transport loader menggunakan Node: WASM hasil dekompresi lolos `WebAssembly.validate`, respons rusak dan HTTP 404 ditolak, request PCK diteruskan tanpa modifikasi. Total artefak hosting lama 14.548.810 byte (termasuk gambar fallback statis), baru 10.896.116 byte (termasuk manifest). Pengurangan total bukan sama dengan pengurangan waktu loading.
