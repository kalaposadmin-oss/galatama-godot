# GALATAMA — Batch 01–02: Fondasi Sekolah Memancing

Baseline GitHub: `643cde5b3f502b2a285b2dbefbcb4f16c663fb09`. Godot 4.8, GL Compatibility.

## Tersedia sekarang

- Menu utama lama masih menyediakan Mulai Latihan dan Cara Bermain. Tombol Sekolah Memancing membuka scene mandiri dengan kartu Nila, Lele, Bawal, memakai font, warna, dan tekstur yang sudah tersedia. Tombol, tap kartu, arah kiri/kanan, Enter, Esc menggunakan transform layout yang sama. Preview arena lama tidak menampilkan sekolah jika scene sengaja tidak termasuk paket isolasi.
- Nila tersedia untuk memulai latihan dasar dengan scene turunan latihan asli; kamera, joran, kontrol, audio, haptic dan FishingSim tidak diubah. Setiap tangkapan yang benar-benar mendarat tersimpan dan dapat dilihat kembali pada kartu Nila. Latihan bebas dari menu utama tidak mengubah progres sekolah.
- Lele dan Bawal adalah kartu materi terkunci, bukan simulasi spesies yang sudah tersedia. Latihan dasar Nila tidak menyelesaikan misi berpemandu atau tantangan akhir.

## Arsitektur yang digunakan

| File | Tanggung jawab |
|---|---|
| `systems/tutorial/tutorial_lesson.gd` | Resource bertipe: ID, judul, materi, gambar, prasyarat, misi dan target tantangan. Tidak memuat algoritma ikan. |
| `resources/tutorial/{nila,lele,bawal}.tres` | Data kurikulum. Nila: 6 checkpoint (pengenalan + 5 teknik), tantangan 5. Lele/Bawal: daftar awal materi, target akhir belum dikunci. |
| `systems/tutorial/tutorial_catalog.gd` | Daftar dan lookup pelajaran. |
| `systems/tutorial/tutorial_progress.gd` | State dan transisi progres, validasi prasyarat, penyimpanan JSON, API penyelesaian untuk batch mendatang. |
| `systems/tutorial/tutorial_session.gd` | Observer penghitung landed yang berasal dari FishingSim; satu pencatatan per tangkapan. |
| `systems/tutorial/nila_practice.gd` | Adapter latihan yang mewarisi training.gd. |
| `scenes/tutorial/school_menu.tscn`, `ui/tutorial/school_menu.gd` | UI sekolah dan navigasi. |
| `scenes/tutorial/nila_practice.tscn` | Entry latihan dasar Nila. |

Progres hanya berubah melalui API TutorialProgress. `begin`, `record_practice_catch`, `complete_mission`, `record_challenge_catch`, `finish` melayani satu sumber state. Urutan misi divalidasi, replay tidak menggandakan misi, challenge baru layak setelah seluruh misi, finish butuh penyelesaian target. Skor adalah umpan balik, bukan ambang kelulusan. Pemandu mendatang harus memanggil API checkpoint dari kejadian FishingSim yang telah tervalidasi; menu tidak menandai selesai secara langsung. Saat ini hanya `begin` dan `record_practice_catch` digunakan dalam pengalaman pemain. API lain diuji dengan fixture, bukan fitur player yang sudah lengkap.

### Penyimpanan

`user://tutorial_progress.json`, versi 1. Per pelajaran: started, completed, missions, practice_catches, challenge_catches, best_score. Data auto_help dicadangkan; pengaturan UI adaptif belum dibuat. File disimpan saat transisi atau landing, tidak setiap frame. Tulis ke file sementara, flush, tutup dan rename; state memori diperbarui setelah penyimpanan berhasil. File yang tidak valid atau versi tidak dikenal ditolak tanpa ditimpa. Belum ada akun, sinkronisasi antardevice, pemulihan data rusak otomatis atau resume pertarungan aktif. Godot Web menggunakan userfs bawaan di IndexedDB; persistensi aktual browser/perangkat belum diuji fisik. Asal situs/browser berbeda adalah penyimpanan berbeda.

## Verifikasi lokal

Godot 4.8.stable.official.6b1d9928d:

- Import editor dan startup headless menu utama, sekolah, latihan Nila: lulus.
- `tests/check_tutorial_foundation.gd`: 65 pemeriksaan, 0 gagal. Status awal, lock, reload JSON, anti-duplikasi, urutan misi, lima tangkapan tantangan, finish nilai 60 dan pembukaan Lele, pembukaan Bawal melalui fixture, schema tidak dikenal, empat ukuran layar sintetis, mouse/sentuhan dan navigasi.
- `tests/check_tutorial_route.gd`: 1.942 frame perbandingan state dan RNG, 1.950 pemeriksaan, 0 gagal. Navigasi scene asli, simulasi Nila dengan seed 722, tangkapan tersimpan, kembali melalui pause, kartu sekolah memuat progres, Lele tetap terkunci.
- Tes regresi sebelumnya: tackle 18 konfigurasi, ikan 45 konfigurasi, angler 961 pose, arena 600 detik simulasi, rig lapak dan dua tetangga masing-masing 3.519 pose; 0 gagal pada masing-masing suite.
- Perintah uji: `godot --headless --editor --import --quit`, lalu `godot --headless --script tests/check_tutorial_foundation.gd`. Untuk rute gunakan direktori data baru: `XDG_DATA_HOME=$(mktemp -d) godot --headless --script tests/check_tutorial_route.gd`. Jangan menjalankan tes rute pada profil pemain.
- CI `.github/workflows/tutorial-checks.yml` menjalankan seluruh `tests/check_*.gd` dengan sandbox data terpisah pada branch pengembangan dan PR terkait; tidak melakukan deployment.
- Uji layout adalah headless/sintetis; kualitas visual GPU, browser WebGL2, kecepatan loading dan HP fisik belum dinyatakan lulus.

## Build Web development

`python tools/build_tutorial_preview.py /path/ke/folder-kosong --gallery-runtime /path/ke/gallery/dist` membatasi resource untuk sekolah dan demo dasar, memakai engine Web single-thread identik dari build galeri tepercaya bila template resmi tidak tersedia. Ukuran tekstur diturunkan hanya pada salinan preview. Notice font ikut. Build scoped PCK 4.639.916 byte, runtime WASM gzip 9.519.862 byte. Startup headless scene sekolah dan Nila dari PCK terisolasi lulus (bukan render WebGL2). Tidak mengubah export preset utama atau deployment production. Untuk build resmi gunakan template Godot Web 4.8 dan preset Web yang sudah ada.

## Batch berikutnya

Implementasi pemandu adaptif, event/telemetry keputusan pemain, demonstrasi langsung dan inset ringan, misi Nila, tantangan 5 nila, evaluasi, jurnal dan progres bantuan. Setelah semua misi dan tantangan benar-benar selesai, Lele terbuka terlepas dari nilai. Setelah Lele selesai, Bawal terbuka. Alat dan ikan detail galeri tidak diintegrasikan ke gameplay pada batch ini. Nilai evaluasi mengikuti bobot dokumen final Nila (15/25/20/25/15), bukan usulan bobot di percakapan berikutnya.
