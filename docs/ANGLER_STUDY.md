# GALATAMA · Studi satu pemancing

Prototipe visual terpisah di Godot 4.8, GL Compatibility. Belum diterapkan ke 29 pemancing lain. Menu, latihan, arena, fisika senar dan FishingSim tetap memakai implementasi semula.

## Mencoba di editor

Jalankan `res://scenes/assets/angler_showcase.tscn` dengan F6. Geser untuk memutar, pilih Sosok, Wajah, Reel atau Joran untuk mengatur ulang kamera. Roda tetikus mengubah jarak. Tekan Jeda atau spasi untuk berhenti. Saat dijeda, tombol gerakan memilih pose kunci. Saat diputar, tombol yang sama memulai bagian itu. Gunakan layar mendatar di HP.

## Model dan animasi

- `scenes/assets/angler_study.tscn` berisi satu karakter yang bisa diinstansiasi terpisah. Satuan meter, sumbu +Z menghadap kolam. Pemanggil mengatur waktu melalui `pose(seconds)`.
- `scripts/arena/study/surface.gd` menyusun penampang dan pipa menjadi mesh berindeks. `portrait.gd` memetakan proyeksi depan dan samping dari tekstur lama `arena_atlas.webp` ke kepala, hidung, rahang dan telinga. Bagian bawah atlas memasok tekstur kain. `outfit.gd` membentuk jersey, celana, sepatu dan kursi.
- `grip.gd` mendefinisikan jari dan alat untuk pose dalam skala manusia. Ini varian animasi ringkas dengan engkol dan rotor terpisah, tanpa mengganti alat tutorial. Pusat tangan kanan mengikuti gagang. Tangan kiri mengikuti putaran knop, beralih ke serok, lalu kembali. Jari memakai pose tetap.
- `angler.gd` menghitung pose absolut dari siklus 16 detik. Siku diselesaikan secara geometris dari bahu, titik pergelangan dan panjang lengan. Kepala, pundak dan pergelangan bergerak terkoordinasi. Urutan menunggu, lempar, sentak, gulung dan serok hanya demonstrasi. Tidak ada tarikan ikan atau benturan yang disimulasikan.
- `shaders/angler_study.gdshader` memakai UV, UV2 dan warna vertex untuk menggabungkan kulit, kain, tekstur wajah dan kilap logam. 13 bagian bergerak atau statis, 40.206 segitiga ketika serok terlihat. Hanya transformasi dan visibilitas diubah per pose.
- `showcase.gd` mengendalikan kamera, latar, bayangan kontak dan antarmuka. Batas di layar sentuh 30 FPS dan skala render 0,82 merupakan target konfigurasi. FPS fisik belum diukur.

## Verifikasi

Dari akar proyek jalankan perintah berikut.

```sh
godot --headless --editor --import --quit
godot --headless --script tests/check_angler_study.gd
godot --headless --quit-after 60 scenes/assets/angler_showcase.tscn
godot --headless --script tests/check_arena.gd
godot --headless --script tests/check_fish_species.gd
godot --headless --script tests/check_tackle_showcase.gd
```

Tes mengambil 961 sampel pada 60 Hz, termasuk batas pengulangan, memeriksa normal, jumlah segitiga, sambungan tangan dan siku, penggunaan ulang mesh, 20 kombinasi gerakan dan sudut kamera, jeda, tombol dan input putar sintetis. Pemeriksaan ini tidak membuktikan ketiadaan irisan antarmesh. Untuk membandingkan FishingSim, samakan seed RNG **dan** nilai `current` di skrip uji karena arus dipilih pada saat inisialisasi.

## Pratinjau Web terpisah

Gunakan folder keluaran kosong di luar proyek. Jalur biasa memerlukan template Web Godot 4.8. Jalur alternatif mengambil runtime single-thread dari hasil galeri lokal tepercaya dengan versi engine identik. Keduanya menggunakan proyek sementara, daftar berkas terbatas dan salinan atlas dengan batas 1.024 piksel. Tidak ada perubahan konfigurasi pada proyek utama.

```sh
python3 tools/build_angler_study.py ../study-web
# Alternatif bila hanya tersedia runtime galeri yang sesuai
python3 tools/build_angler_study.py ../study-web-reuse --gallery-runtime ../gallery-opt-preview/dist
```

Untuk menyertakan rekaman bila WebGL2 tidak tersedia, jalankan langkah opsional berikut. Perender CPU GDScript membaca mesh, pose, normal dan UV asli di proyek sumber. Pencahayaan dan sampling merupakan pendekatan terpisah. Video ini tidak mengukur performa GPU atau membuktikan render WebGL2. FFmpeg hanya mengemas bingkai menjadi MP4 tanpa audio.

```sh
mkdir -p ../study-frames
cp tools/render_angler.gd.txt ../study-frames/render.gd
godot --headless --script ../study-frames/render.gd -- ../study-frames -3 288
ffmpeg -framerate 18 -i ../study-frames/%04d.png -an -vcodec libx264 -pix_fmt yuv420p -crf 16 -movflags faststart ../study-frames/motion.mp4
python3 tools/build_angler_study.py ../study-with-review --proofs ../study-frames
```

Opsi `--proofs` juga dapat dipakai bersama `--gallery-runtime`. Halaman `review.html` memuat rekaman dan gambar detail secara terpisah. Browser dengan WebGL2 membuka scene Godot di halaman utama. Pada kegagalan inisialisasi, halaman mengarahkan ke rekaman dengan keterangan. Pastikan uji WebGL2 dan HP fisik dilakukan sebelum menerima kualitas akhir.

## Batas sebelum integrasi

- Tinjau bentuk jari, sambungan lengan dan pose mencengkeram dari samping dan depan. Wajah belum memiliki ekspresi dinamis. Serok muncul khusus pada bagian akhir. Ujung joran bisa keluar bingkai di tampilan dekat.
- Jangan menggandakan model detail ini ke seluruh kolam. Setelah persetujuan visual, ukur satu model di HP dan rancang versi lebih ringan untuk jarak menengah dan jauh. Pertahankan penjadwalan aktivitas dan batas instans arena.
