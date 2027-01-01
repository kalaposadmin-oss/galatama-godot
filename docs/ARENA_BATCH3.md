# GALATAMA — Batch 3: Arena dan aktivitas pemancing bot
Status: prototipe showcase, belum terintegrasi gameplay dan menunggu ACC visual.
Batch 2 fish gallery: ACC visual pengguna (preview v5, source game f958af9). Galeri tetap terpisah.

## Arena
- Kolam 36 × 18,4 meter, 15 lapak per sisi, total 30. Lapak 08 untuk pemain; 29 NPC lain. Lingkungan shelter, jalur, nomor lapak, perlengkapan, vegetasi.
- Kamera dari mata pemancing atau overview; drag mouse/touch. Mode Ringan/Detail dapat ditukar.
- Kepala dan jersey 3D memakai penampang dan UV dari angler_mesh.gd. Atlas buatan ImageGen berisi satu wajah fiktif dengan dua sudut, kain, dan beton. Semua bot berbagi wajah. Lengan dan kaki masih memakai bentuk sederhana. Ikan hasil tangkapan bot berupa siluet murah, bukan model Batch 2; belum ada suara atau animasi serok ber-rig. Pemain belum bisa memancing di showcase ini.

## Pemisahan dan biaya
- `scripts/arena/angler_activity.gd`: state machine independen tiap bot dengan empat kecenderungan dan tujuh keadaan (racik, lempar, tunggu, sentak, fight, angkat, reset), hasil berhasil/lepas, berat dan catatan. Satu RNG dari seed per sesi; tidak memakai FishingSim atau fisika penuh pemain. Seed test eksplisit.
- `arena_anglers.gd`: enam MultiMesh bersama dengan 40 bagian per bot (1.160 instance); tubuh, tangan, joran, tali, float, riak, ikan dan hoop. LOD berdasarkan jarak kamera: 18/8/3 Hz ringan; 30/12/5 Hz detail. Bukan pengurangan mesh berbasis jarak, yang dipangkas adalah frekuensi update transform.
- `arena_world.gd`: empat batch instanced untuk lingkungan, 30 label lapak, satu plane air opaque dengan tiga gelombang sinus sederhana. Pantulan semu dari arena_bank.webp (turunan shore.png), penggelapan kontak di lantai, tanpa bayangan dinamis, SubViewport, rigidbody, navmesh, atau satu scene AI per bot.
- `arena_showcase.gd`: kamera, HUD, tick simulasi 5 Hz, cap 30 FPS dan 70% skala render 3D pada mode ringan. Desktop 60 FPS dan 100% skala. Ini target, bukan pengukuran FPS HP. Mode ringan otomatis saat mobile/coarse pointer, manual toggle tersedia.
- `scenes/assets/arena_showcase.tscn`: scene showcase terisolasi. Tidak mengubah scene atau rules latihan.

## Uji & export
```sh
godot --headless --editor --import --quit
godot --headless --quit-after 60 scenes/assets/arena_showcase.tscn
godot --headless --script tests/check_arena.gd
python3 tools/build_fish_gallery.py --target arena /path/ke/folder-kosong
```
Test 600 detik simulasi seed 7755 menghasilkan 260 tangkapan dan 105 gagal; semua 7 state diuji, 29 slot unik, determinisme, transform, 1.160 instance, LOD dan mode kamera/kualitas. 0 gagal. Hasil ini bukan benchmark fisik.
Proyek preview membawa 10 resource utama; membawa dua tekstur WebP dengan mipmap, tanpa gameplay. Engine Web gzip tetap sekitar 9,1 MiB. Browser pengujian sebelumnya tidak mendukung WebGL2; pengukuran real FPS dan review tampilan perlu perangkat pengguna. Pertahankan galeri Batch 2 dan production.

## Revisi visual kedua
Proyeksi CPU model dari depan dan samping diperiksa tanpa shader GPU. Validasi WebGL2 dan FPS perangkat fisik tetap terbuka. Biaya transformasi bertambah dibanding versi 1. Jalankan tes lapak 08 dan overview pada mode Ringan dan Detail sebelum integrasi.
