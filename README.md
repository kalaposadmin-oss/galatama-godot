# GALATAMA — Tirta Desa

**Prototipe Godot v0.0.13 • Main menu & fishing loop**  
Checkpoint: 1 Januari 2027. Proyek mandiri, terpisah dari Desa Emmaus dan demo web GALATAMA.

Satu lapak, satu kolam latihan, satu joran, satu umpan dan satu spesies nila dengan empat pola individu. Tujuannya menguji rasa memancing: membaca kambangan, mengendalikan tekanan saat ikan melawan, dan membawa ikan ke serok. Tidak membutuhkan addon atau internet.

## Buka di Godot

1. Simpan v0.0.1 sebagai cadangan. Ekstrak ZIP versi baru ke folder **berbeda**.
2. Buka **Godot 4.8 Standard**, ke Project Manager.
3. Klik Import, pilih `project.godot` dalam folder `galatama-godot-v0.0.3`, lalu Import & Edit.
4. Tunggu impor aset selesai, tekan F5.

Ini source project untuk editor Godot. Belum ada APK atau EXE siap install dan belum dipasang pada GitHub Pages.

## Cara main

| Tahap | Laptop | HP landscape (input telah diprogram) |
|---|---|---|
| Pilih spot | Klik/geser air, WASD/panah | Ketuk atau geser langsung pada air, joystick kiri juga bisa |
| Lempar | Tahan Spasi sampai tenaga sesuai, lalu lepas | Tarik tombol AYUN ke belakang/bawah, ayun ke atas dan lepas. Menahan lalu melepas juga bisa |
| Baca kambangan | Perhatikan pembesar kiri atas | Perhatikan pembesar kiri atas |
| Sentak | Tekan Spasi sekali ketika tarikan menetap | Ketuk tombol SENTAK. Input diterima langsung saat ditekan |
| Lawan ikan | Tahan/lepas Spasi untuk menggulung, WASD/panah untuk arah dan angkat-turunkan joran | Joystick kiri mengendalikan joran, putar reel searah jarum jam dengan jari kanan. Lepas untuk menghentikan |
| Drag | Q mengurangi, F menambah; Normal bawaan | Tombol −/+ di panel DRAG, sebelum lempar atau saat fight |
| Serok | E saat ikan dekat dan tanda SEROK aktif | Ketuk SEROK |
| Coba lagi | Spasi setelah hasil atau R | MANCING LAGI |
| Bantuan | H | BANTUAN ON/OFF |
| Jeda | Esc | Ikon jeda |
| Catatan sesi | Klik CATATAN di header saat siap | Ketuk CATATAN saat siap |
| Efek suara | Klik SUARA ON/OFF | Ketuk SUARA ON/OFF |

### Teknik yang perlu dipelajari

- Coba spot tengah, tepi, atau sisi kiri lebih teduh. Bidikan dan tenaga menentukan titik jatuh; percikan berlebihan dapat membuat ikan lebih lama mendekat.
- Kambangan tersendal sebentar belum tentu dimakan. Tunggu tarikan yang menetap atau geser ke samping. Saat tanda SENTAK menyala (bantuan ON), tekan langsung. Waktu respons awal 4,5–5 detik bergantung pola ikan; ini nilai tuning game, bukan aturan pasti di dunia nyata.
- Setelah terkait, ikan mungkin lari menjauh, menyamping, menyelam, mendekat atau beristirahat. Berat tidak dapat ditebak pasti dari float.
- Ketika drag melepas senar, **lepas reel**. Spool melepas senar, joran melengkung, dan klik drag berbunyi. Putar reel lagi saat tarikan turun. Bila senar kendur, ambil kelonggaran segera.
- Tekan W/joystick ke atas untuk mengangkat joran, S/joystick ke bawah untuk menurunkannya; gulung terutama saat menurunkan secara terkendali. A/D mengubah arah tekanan.
- Jangan terus menggulung melawan drag. Model keausan senar akan menambah risiko putus. Mode bantuan memperlihatkan tekanan dan kondisi senar.
- Jika ikan sudah lelah, berada dekat serok dan bergerak terkendali, tekan SEROK. Berat ditampilkan setelah pendaratan.

## Rencana tutorial bertingkat

Rancangan tutorial tiga ikan (Nila → Lele → Bawal), pemandu, setelan kedalaman dan perlengkapan ada di [docs/GALATAMA_TUTORIAL_PROGRESSION_SPEC.md](docs/GALATAMA_TUTORIAL_PROGRESSION_SPEC.md). Ini rancangan yang belum diimplementasikan; build saat ini tetap satu kolam latihan dengan satu set otomatis dan nila.

## Perubahan dari v0.0.1

- Cue tarikan menetap dan validasi sentak menggunakan keadaan simulasi yang sama. Tidak ada jeda tersembunyi 0,28 detik dan klik/tap tidak menunggu pelepasan jari.
- Empat profil individu: pencicip, penarik pelan, pelari samping, penyembur kuat. Pemilihan profil dengan kantong acak agar satu jenis variasi tidak terus mendominasi.
- Berat, tenaga ikan, stamina, perilaku dan inersia dipisahkan. Lari ikan berubah dengan waktu, arah dan kondisi; lawan nyata dalam simulasi gaya.
- Drag otomatis Normal serta setelan Longgar/Ketat, spool membayar senar, reel/drag berinteraksi dengan tegangan, keausan dan kelonggaran.
- Lengkung joran dan senar merespons arah serta beban. Lemparan melengkung, air punya drift, fish wake, dan transparansi terbatas.
- Animasi ikan 3D dari kaitan sampai serok. Kamera inset mengikuti fokus kambangan lalu jejak, dan pada hasil memotret sisi ikan yang sama.
- Hasil berisi nila, berat, profil, spot, waktu fight, rekor, sasaran latihan dan saran. Catatan menyimpan hingga 12 tangkapan terbaru selama sesi aktif.
- Efek mekanis asli berupa splash, sentak dan klik reel/drag dibuat prosedural; tidak ada musik.

## Batas dan verifikasi

- Godot headless memuat scene dan satu alur terintegrasi dengan sentuh bidik, casting, sentak langsung, fight, serok, hasil dan catatan berjalan.
- Kalibrasi 32 seed untuk pengendali otomatis yang membaca drag/tegangan setiap 0,4 detik menghasilkan 32 pendaratan; pembanding reel terus menghasilkan 4 pendaratan pada 32 seed yang sama. Durasi fight sukses pengendali responsif rata-rata sekitar 24 detik. Ini simulasi input, bukan uji orang nyata atau bukti final fun/balancing.
- **Belum diuji pada layar GPU/laptop dan HP nyata**. Kejelasan model 3D, shader transparan, kamera hasil, kenyamanan dua jempol, suara dan FPS perlu playtest.
- Panorama kolam adalah gambar asli proyek. Geometri alat, air, ikan, serok dibuat 3D. Model ikan bertekstur dengan deformasi sederhana, belum rig animasi sirip/tangan lengkap.
- Senar menggunakan pegas/redaman dan kurva pendekatan; keausan adalah model gameplay hasil tuning, bukan simulasi material atau ukuran gaya yang terkalibrasi pada joran nyata. Model kambangan masih penyederhanaan. Serok berbantuan belum memakai validasi volume jaring manual.
- Catatan hanya hidup selama sesi, belum persist ke disk. Belum ada banyak kolam, joran/umpan berbeda, ekonomi, multiplayer, akun, lomba atau sistem level.
- `docs/REFERENSI_VISUAL.png` ialah mockup target, bukan tangkapan layar build.

## Struktur

- `project.godot`, `scenes/training.tscn` — proyek.
- `scripts/fishing_sim.gd` — sumber kebenaran gameplay, 60 Hz.
- `scripts/fish_profiles.gd` — data empat profil individu.
- `scripts/training.gd` — scene, kamera, alat, input, kurva, efek suara.
- `scripts/fishing_hud.gd` — tampilan, bantuan, hasil dan catatan.
- `scripts/fish_model.gd`, `shaders/` — mesh dan shader asli.
- `assets/` — gambar konsep asli serta font dengan lisensi.
- `docs/GALATAMA_FISHING_MECHANICS_SPEC.md` — snapshot **rancangan v0.4-draft**, tidak otomatis semuanya sudah dibuat.
- `docs/IMPLEMENTATION_v0.0.3.md` — catatan implementasi, parameter dan fokus uji.


## Live preview Web

Repository ini menggunakan Godot 4.8 stable dan preset Web tanpa multithreading, dengan renderer Compatibility yang sudah ada. Push ke main memicu workflow Godot Web Preview. Build di runner GitHub Actions memakai export template resmi dan hanya hasil export yang disajikan oleh Pages.

- Target preview: https://kalaposadmin-oss.github.io/galatama-godot/
- Status build: https://github.com/kalaposadmin-oss/galatama-godot/actions
- Pengaturan Pages: Source = GitHub Actions.
- Demo Three.js sebelumnya tetap berada di repository galatama, tidak disentuh.

Untuk export Web manual: install export templates Godot 4.8 yang sesuai, buka Project > Export > Web, lalu export ke export/index.html. Sajikan menggunakan server HTTP/HTTPS, bukan membuka file langsung. Export Web memerlukan browser dengan WebGL 2 dan WebAssembly.

## Optimasi performa v0.0.3

Versi ini mengurangi beban visual pada HP dengan GPU terbatas sambil menjaga loop memancing dan tampilan utama: simulasi tetap 60 Hz, sedangkan mesh joran/senar dan HUD diperbarui sekali per frame render. SubViewport untuk kamera kambangan/ikan memakai resolusi 320×180 tanpa MSAA dan hanya dirender saat diperlukan dengan target sekitar 12 Hz. Mesh senar memakai lebih sedikit segmen, shader air menghitung gelombang lebih ringan, dan MSAA scene utama dimatikan. Konfigurasi ETC2 untuk ekspor Web tetap dipertahankan. PWA aktif agar browser dapat menyimpan build setelah muatan pertama dan membuka build yang pernah dimuat ketika offline.

PWA tidak mengurangi waktu unduhan kunjungan pertama; cache membantu kunjungan berikutnya setelah build selesai dimuat. Perubahan grafis menurunkan kerja per frame secara struktural, tetapi belum membuktikan angka FPS di semua HP. Tidak ada perangkat Android fisik dalam lingkungan build ini; uji FPS, suhu, dan jeda sentak tetap perlu dilakukan pada beberapa perangkat nyata.


## Catatan checkpoint v0.0.7

- Optimasi sentakan, warmup model ikan, render kamera inset, dan geometri joran/senar dicatat di [docs/PERFORMANCE_v0.0.3.md](docs/PERFORMANCE_v0.0.3.md).
- Setelan Godot, kontrol dan batas perubahan v0.0.7 dijaga di dokumen performa yang sama.
- Live preview: https://kalaposadmin-oss.github.io/galatama-godot/ (GitHub Pages otomatis setelah push ke main).
- Workflow export dan deploy yang berhasil diverifikasi untuk checkpoint v0.0.7.


## Haptic feedback v0.0.8

Game memberi pulsa kecil saat ikan mencicipi umpan, pola lebih tegas saat kambangan memberi tanda mantap, dan getar konfirmasi setelah sentakan berhasil mengaitkan ikan. Getar bisa dinonaktifkan melalui menu jeda. Browser atau perangkat yang tidak mendukung haptic tetap dapat dimainkan dengan tanda visual dan audio.

Detail implementasi dan setelan tersimpan di [docs/PERFORMANCE_v0.0.3.md](docs/PERFORMANCE_v0.0.3.md).

## Checkpoint v0.0.9 — sensitivitas kambangan

Jendela sentak acak per profil: 1,35–2,15; 1,9–2,8; 1,1–1,8; 0,85–1,45 detik. Nilai tuning awal, bukan aturan biologis. Kualitas kait menurun mendekati akhir jendela; sentilan kecil lebih pendek dan dangkal. Haptic, warmup, fullscreen dan fisika fight dipertahankan. Perlu playtest HP sebelum ACC. Belum ada sistem level baru.

## Checkpoint v0.0.10 — fight feedback

Weight influence on fish power increased from .47 to .72; final surge duration varies .85–1.35 seconds and thrust multiplier is 1.48. Fight haptics distinguish drag onset and loaded direction changes, with a .65-second cooldown; heavier fish get longer pulses. Existing bite timing and render settings unchanged. Requires build verification and mobile playtest; v0.0.9 accepted by player.

## Checkpoint v0.0.11 — line risk calibration

Wear from simultaneous reel and drag is scaled by smoothstep(3.8,12.5,tension); worn line fails only under load above 5.0. Overload break threshold and slack rules unchanged. Danger haptic on high tension or worn line under load, with hysteresis and existing cooldown. No render changes. Statistical balance and build still require verification.

## Checkpoint v0.0.12 — casting and landing polish

Cast follow-through, line sway, camera response and float settling scale with cast power. Fish seats into net for .70 seconds before lift, with swim animation fading as lifted. Existing ballistic trajectory, splash shader, bite and fight rules, and render budget retained. Splash shader itself unchanged. Build and mobile visual playtest pending.


## Menu utama v0.0.13

- Scene awal sekarang menampilkan arena malam dengan kolam panjang, sembilan lapak berjajar, siluet pemancing, lampu hangat, dan navigasi yang ramah sentuh.
- Tombol **Mulai Latihan** membuka scene memancing yang sudah ada. Panduan menjelaskan arah umpan, lemparan, pembacaan kambangan, sentakan, dan fight.
- Tombol **Menu Utama** tersedia dari layar jeda. Sistem fight, input memancing, hasil tangkapan, dan visual scene latihan tetap memakai implementasi sebelumnya.
- Arena menu dibuat dari mesh Godot ringan; tidak memerlukan Blender, gambar UI yang dipanggang, addon, atau aset berat tambahan.
- Mode tambahan, ekonomi, banyak kolam, multiplayer, serta pilihan perlengkapan masih rencana dan belum masuk v0.0.13.
- Verifikasi build Web dan live preview mengikuti status workflow GitHub Actions setelah commit ini.


## Arena uji dua tetangga (branch pengembangan)

- Scene terpisah: `res://scenes/assets/galatama_neighbors.tscn`; kamera/alat pemain seperti demo awal, tanpa tangan atau badan.
- 30 lapak fisik, bot karakter ACC di lapak 07 dan 09, pemain di 08. Bot hanya visual independen; belum ada lomba/29 bot.
- Dokumentasi, batas, test dan Web export: [docs/NEIGHBOR_ARENA_PREVIEW.md](docs/NEIGHBOR_ARENA_PREVIEW.md).

## Sekolah Memancing — Batch 01–02

Menu utama sekarang menyediakan Sekolah Memancing (Nila, Lele, Bawal). Nila membuka latihan dasar yang sama dengan demo asli dan menyimpan jumlah tangkapan latihan di profil lokal `user://tutorial_progress.json`. Lele dan Bawal belum dapat dimainkan; prasyarat serta API penyelesaian misi sudah disiapkan. Latihan dasar tidak menyelesaikan tutorial lengkap. Nilai rendah tidak menjadi gerbang progres. Lihat [dokumentasi implementasi dan hasil uji](docs/TUTORIAL_FOUNDATION_BATCH_01_02.md). Pemandu, demonstrasi dan evaluasi menyusul.

### Development — Tutorial Batch 03A

Sekolah Nila: pengenalan Kak Bima, perlengkapan model 3D, contoh lempar nyata, praktik lempar berumpan balik adaptif, dan penyimpanan checkpoint. Latihan bebas tetap tersedia. Materi lanjutan belum terbuka. Lihat [dokumentasi Batch 03A](docs/TUTORIAL_BATCH_03A.md).
