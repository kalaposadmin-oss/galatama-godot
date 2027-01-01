# GALATAMA — Batch 2 revisi tekstur

Buka `scenes/assets/fish_species_showcase.tscn` dengan Godot 4.8 dan jalankan F6. Pilih Nila, Lele, atau Bawal. Geser model untuk memutar kamera. Tombol ukuran memilih skala 0,75 / 1 / 1,30. Skala ini hanya berlaku untuk galeri. Tombol gerak menampilkan diam, berenang, menyambar, meronta, dan diangkat.

## Model dan tekstur

- `scripts/assets/fish_species_factory.gd` membangun badan dari penampang 3D dengan tinggi dan lebar per titik anatomi, dua sisi bertekstur, sirip lentur serta empat pasang sungut berbentuk tabung pada Lele. Sumbu lokal +X menuju kepala.
- Nila memakai `assets/nila.png` dari demo. `assets/lele.webp` dan `assets/bawal.webp` dibuat dengan ImageGen lalu dikonversi ke WebP memakai Godot. Keduanya ilustrasi realistis. Bawal mengacu pada pacu air tawar berperut jingga.
- `shaders/species_preview.gdshader` memakai UV untuk pigmen dan UV2 untuk kelenturan sirip. Mata, bibir, dan garis tutup insang berada pada tekstur. Kedua sisi memakai citra yang sama. Periksa distorsi dari depan, belakang, dan atas sebelum integrasi. Rahang bawah melentur saat menyambar tanpa sendi mulut terpisah.
- `scripts/assets/fish_species_actor.gd` mengatur pose dan ukuran. `scripts/assets/fish_species_showcase.gd` mengatur presentasi dan kamera. Model galeri tidak mengganti FishModel pada latihan.
- Satu surface per ikan. Nila 5.608 segitiga, Lele 6.414, Bawal 5.552. Angka ini tidak mengukur FPS.

## Verifikasi revisi dari aa097e9

Jalankan dari direktori proyek dengan Godot 4.8.

    godot --headless --editor --import --quit
    godot --headless --quit-after 50 scenes/assets/fish_species_showcase.tscn
    godot --headless --script tests/check_fish_species.gd
    godot --headless --script tests/check_tackle_showcase.gd

Galeri berjalan headless. Tes ikan mencakup 45 konfigurasi, geometri, normal, keberadaan tekstur, UV, pose, dan kamera. Tes peralatan mencakup 18 konfigurasi. Pemeriksaan proyeksi CPU memakai segitiga, depth buffer dan UV dari mesh pada dua sudut tanpa shader GPU. Uji WebGL2, kualitas animasi, sentuhan dan performa HP tetap memerlukan pemeriksaan pada perangkat. Jangan mengintegrasikan ke gameplay sebelum persetujuan visual.
