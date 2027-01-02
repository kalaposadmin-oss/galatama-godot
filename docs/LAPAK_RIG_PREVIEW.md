# GALATAMA — Lapak uji rig pemancing

> Arsip percobaan: pengguna menolak tampilan tangan/badan pemain. Jalur review berikutnya adalah [arena dua tetangga](NEIGHBOR_ARENA_PREVIEW.md), pemain kembali ke demo tanpa badan.

## Batas batch
- Satu lapak first-person sebagai scene terpisah: `res://scenes/assets/angler_lapak_test.tscn`.
- Geometri tangan, pakaian, reel, dan material diambil dari studi pemancing 3D yang di-ACC. Kepala, leher, torso dan proporsi karakter tidak diubah; tidak ada bot.
- Ini integrasi visual rig articulated/IK dua ruas (bukan skeleton skinned baru). Gerak reel, ujung joran, tekukan, senar, dan serok bersumber dari sim yang sudah ada, bukan animasi looping studi.
- Gameplay, tuning, kontrol sentuh, haptic, audio, kamera zoom, HUD, serta scene training utama tidak diubah.
- Kamera lapak uji lebih lebar (FOV 60° vs 52°) dan sedikit menunduk agar reel tidak terpotong; bidikan tetap menggunakan ray kamera aktual. Proyeksi titik grip, crank, dan tangan kiri diuji pada sembilan kombinasi arah dan power.

## Alur implementasi
| Modul | Tanggung jawab |
| --- | --- |
| `scripts/training.gd` + `scripts/fishing_sim.gd` | Simulasi, kontrol dan dunia asli; tidak diubah |
| `scripts/arena/study/lapak_test.gd` | Subclass visual, kamera 60° dengan bidikan sedikit lebih rendah, mengganti handle lama, menyesuaikan radius pangkal rod dan keluar senar dari spool, integrasi serok |
| `scripts/arena/study/lapak_arms.gd` | Dua tangan, lengan atas/bawah, IK, reel, rotor serta grip serok; membaca transform dan laju asli |
| `scripts/arena/study/angler.gd` | Fungsi IK bersama; klip studi lama tetap |
| `scripts/arena/study/grip.gd` | Varian handle-only supaya tidak ada dua joran; pemanggilan studi lama tetap lengkap |
| `tools/build_lapak_test.py` | Proyek export sementara dengan allowlist, menu kembali ke lapak uji, aset lain tidak masuk |

## Optimasi
- 10 instance mesh rig (dua pasang lengan memakai ulang mesh sleeves); 15.836 segitiga rig selain batang serok sederhana.
- Tidak membuat ulang mesh rig setiap frame. Mesh dinamis joran/senar tetap mengikuti kebijakan update asli (20–30 Hz pada mobile web).
- Kamera inset tidak merender lengan/reel, tidak menambah SubViewport atau bot.
- Satu material atlas untuk rig; bayangan rig dinonaktifkan.
- Export Web single-thread, atlas 1024, shore 1536 dan nila 1024 pada salinan build saja. Source texture tetap.
- Loader gzip WASM memiliki batas 90 detik dan pesan kegagalan; tidak memakai service worker/cache versi lama.
- Pack 4.586.576 byte, engine gzip 9.519.862 byte, total sekitar 14,44 MB (desimal). Besar engine tidak bisa dihilangkan hanya dengan optimasi rig.

## Pengujian aktual
Godot 4.8.stable.official.6b1d9928d:
- Import/editor dan runtime headless scene: lulus, tanpa error parser.
- `tests/check_angler_study.gd`: 961 pose, 20 cue/kamera, 0 kegagalan; studi lama tetap.
- `tests/check_lapak_rig.gd`: 3 seed, 3 hasil Nila, 3.519 pose, 0 kegagalan. Membandingkan seluruh property script FishingSim dan state RNG terhadap instance baseline untuk setiap langkah; memeriksa panjang tulang, kontak, transform finite, ID mesh, layer zoom dan handler sentuh/pause. Salah satu trial memakai jalur mesh mobile.
- Import ulang dan test yang sama dalam proyek Web isolasi, export PCK, startup native headless dengan pack hasil export: lulus.
- Export memakai runtime Web single-thread versi 4.8 yang sama dari build galeri sebelumnya; template full export tidak terpasang di environment ini.
- Browser lokal tidak dapat diluncurkan (binary Chromium tidak lengkap). Pengujian visual WebGL2 nyata, sentuhan perangkat fisik, FPS GPU HP, naturalitas pose dari kamera permainan dan performa pembukaan di jaringan HP masih butuh review.
- Pantau masuknya tangan pada frame kamera/HUD dan kontak serok pada uji visual; jangan menganggap tes geometri sebagai ACC artistik. Rig tidak memakai deformasi kulit continuous skeletal.

## Cara menjalankan
```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/check_angler_study.gd
godot --headless --path . --script tests/check_lapak_rig.gd
godot --path . res://scenes/assets/angler_lapak_test.tscn
python tools/build_lapak_test.py /tmp/galatama-lapak-web
# Jika template tidak tersedia, gunakan runtime dari build galeri terpercaya yang persis seversi:
python tools/build_lapak_test.py /tmp/galatama-lapak-web --gallery-runtime /path/to/gallery/dist
```
Development Preview terpisah dari GitHub Pages produksi. Tidak merge ke main atau menjalankan workflow production.
