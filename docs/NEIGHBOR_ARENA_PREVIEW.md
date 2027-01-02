# GALATAMA — Arena uji dua tetangga (02 Januari 2027)

## Keputusan visual yang sudah disetujui pengguna
- Pemain utama **tanpa badan dan tanpa tangan tampak**, sama seperti demo latihan yang sudah diterima.
- FOV normal **52°**, posisi mata (0, 1.48, 1.70), bidikan, kamera kambangan, joran, reel, senar, kontrol dan HUD asli. Tidak ada rig tangan pemain pada arena ini. Preview rig orang pertama sebelumnya tidak lagi menjadi jalur review.
- Arena berbentuk kolam galatama persegi panjang dengan dua barisan lapak teratur, lantai beton, batas kolam, atap terbuka dan papan nomor fisik. 30 lapak fisik (15 per sisi); pemain nomor 08, bot nomor 07 dan 09, 27 lainnya kosong.
- Kedua NPC memakai geometri, proporsi, material, pakaian, wajah dan leher persis dari studi pemancing yang telah ACC. Tidak ada perubahan proporsi.
- Nama kontrol **Lapak 07 / Lapak 09** untuk melihat tetangga. Karena mata pemain menghadap air, badan pemancing yang sejajar di tepi kolam memang berada di luar pandangan normal. Kontrol opsional ini hanya membuka pandangan samping saat siap/menunggu; posisi mata tidak berpindah. Pilih tombol lagi untuk kembali. Otomatis kembali setelah 8 detik saat siap, 3 detik saat menunggu, perubahan fase (misalnya taste/bite), jeda atau saat berinteraksi dengan pancing. HUD asli disembunyikan sementara saat menoleh supaya tidak menampilkan reticle yang salah. Tidak ada perubahan ray bidikan normal.

## Implementasi nyata
| File | Fungsi |
| --- | --- |
| `scenes/assets/galatama_neighbors.tscn` | Scene uji yang dapat dimainkan |
| `scripts/arena/neighbor_training.gd` | Turunan training asli; memakai dunia bank baru, mengatur bot dan pandangan samping opsional |
| `scripts/arena/neighbor_venue.gd` | 30 lapak fisik, coping, dua atap, penomoran, latar fotografis asli; batch MultiMesh untuk kotak statis |
| `scripts/arena/neighbor_anglers.gd` | Dua karakter lengkap, waktu aktivitas independen dengan durasi tunggu/fight bervariasi, garis senar, kambangan, hasil serok visual |
| `scripts/arena/neighbor_controls.gd` | Rect tombol yang sama untuk tampilan dan hit-testing |
| `scripts/arena/study/angler.gd` | Tambahan opsi berbagi mesh/material antarinstans, tanpa mengubah pose atau model |
| `scripts/training.gd` | Dua hook visual `build_bank`, `backdrop_position`; implementasi default sama persis |
| `tools/build_lapak_test.py --neighbors` | Web export allowlist tersendiri, menu kembali membuka arena uji, tidak mengubah proyek utama |

Kedua NPC hanya dekorasi animasi, bukan kompetitor sebenarnya. Tangkapan mereka tidak mengubah stok ikan, hasil pemain, skor, RNG pemain atau algoritma memancing. Animasi memakai lima cue pose dari studi 16 detik, dengan jam masing-masing yang diperlambat saat menunggu/fight; bukan rekaman video. Fish/float bergerak secara visual. Belum ada LOD untuk 29 NPC atau sistem lomba.

## Anggaran render
- 40.206 segitiga pada satu rig lengkap saat serok aktif, dua rig berbagi seluruh mesh/material. Hanya transform pose berubah, bukan mesh dibangun per frame.
- Dua waktu pose independen, pembaruan nominal 24 Hz desktop / 15 Hz HP. Segmen senar memakai ulang mesh silinder, kambangan memakai ulang mesh kapsul.
- Ikan bot berbagi mesh dari ikan pemain yang sudah dibuat, menggunakan salinan material terpisah agar animasi NPC tidak mengubah ikan pemain.
- Layer 2 NPC hanya dirender kamera utama, tidak pada inset. Culling normal Godot tetap aktif. Tidak ada viewport tambahan, skeleton baru, physics NPC, partikel atau shadow dinamis tambahan.
- Geometri venue statis dibatch berdasarkan warna. Air menggunakan shader asli; tekstur sumber tak berubah. Ekspor isolasi memakai tekstur preview ukuran sama seperti sebelumnya.
- Dua bot dekat adalah batas batch saat ini. Performa 29 bot tidak boleh diasumsikan dari batch ini.

## Pengujian dan batas
`tests/check_neighbor_arena.gd` membandingkan **3.519 pasang pose pemain** selama tiga sesi dengan seed dan arus sama, termasuk seluruh properti FishingSim dan RNG; ketiganya memperoleh Nila. Kamera dan handle pemain sama dengan baseline saat bermain; dua NPC mencakup semua lima cue, mesh ID tetap, kontak ujung joran/float terjaga. Nomor lapak unik, model sama, posisi tetangga dan arah duduk benar, kepala/joran berada dalam frustum saat menoleh. Tes tombol, pemulihan ray bidikan, bite, pause, dan layer inset lulus. Satu sesi memakai cadence mobile. Tidak ada error dalam tes ini.

Import/editor, runtime headless, uji studi karakter (961 pose), rig lama (3.519 pose), arena lama (600 detik simulasi), galeri ikan (45 konfigurasi), galeri alat (18 konfigurasi), dan uji arena baru seluruhnya lulus tanpa kegagalan. Build terisolasi mengulang import dan tes arena; export PCK Web memakai runtime Web single-thread Godot 4.8 identik dari galeri karena template full export tidak terpasang. Pack hasil export dapat startup headless. Total distribusi sekitar 14,46 MB (PCK 4,60 MB, WASM gzip 9,52 MB).

Ini bukan pengujian kualitas render browser, irisan geometri, FPS pada perangkat fisik atau animasi laga kompetisi yang nyata. Tampilan 3D arena perlu ACC pengguna. Uji berikutnya fokus melihat robot dekat dari sisi dan memastikan perangkat HP tidak tersendat saat menoleh/sentak.

## Menjalankan
```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/check_neighbor_arena.gd
godot --path . res://scenes/assets/galatama_neighbors.tscn
python tools/build_lapak_test.py /tmp/galatama-neighbors-web --neighbors
# Runtime Web single-thread versi yang sama bila template resmi tidak terpasang:
python tools/build_lapak_test.py /tmp/galatama-neighbors-web --neighbors --gallery-runtime /path/to/gallery/dist
```

Mode `--neighbors` adalah jalur review ini; tanpa flag, build lama rig tangan tetap tersedia sebagai arsip pengembangan. Development Preview privat terpisah dari GitHub Pages. Jangan merge main atau deploy production sampai disetujui.
