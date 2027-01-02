# GALATAMA — Batch 03A: fondasi pengenalan dan lemparan Nila

## Baseline dan batas perubahan

- Branch: `codex/architecture-refactor`
- Baseline GitHub: `5c1279663ee3b2881201f05f66ddafe6c167a898`, tree `d15e2e007ea2e95808a3021793fe22ea7fd2c86e`.
- Engine: Godot 4.8.stable.official.6b1d9928d, Compatibility renderer.
- Design: arena master Tirta Desa siang hari (panorama kebun, air hijau, panel gelap translusen, aksen emas, Inter). Tidak mengganti dengan arena malam low-poly atau gambar statis pengganti gameplay.
- `scripts/training.gd`, `scripts/fishing_sim.gd`, profil ikan, shader gameplay, kontrol, audio, getaran, kamera first-person, dan aset gameplay asli tidak berubah. Tidak ada badan/tangan pemain lokal.
- Tidak mengubah branch main, merge, ataupun deployment produksi.

## Perjalanan pemain

1. Home: Sekolah Memancing menjadi aksi utama; Latihan Bebas tetap membawa ke demo lama; Cara Bermain adalah ringkasan aturan; kompetisi belum tersedia.
2. Sekolah: kartu Nila, Lele, Bawal; status/progres nyata dari penyimpanan lama. Lele/Bawal tetap terkunci.
3. Nila: Kak Bima, model 3D dengan mesh, rig dan pose karakter pemancing yang telah ACC. Khusus mentor, atlas wajah clean-shaven dengan senyum ringan dibuat melalui GPT ImageGen dari atlas karakter approved; kompres WebP 1024x1024. Tidak mengambil model eksternal. Atlas lama dan ukuran leher tidak diubah. Mentor berpakaian kasual dengan jersey dan topi, berbicara lewat teks, belum ada voice atau lip sync.
4. Pengenalan nyata: joran, reel/drag, senar, kambangan, pemberat, kail+umpan, serok. Model dari factory asli, satu objek aktif per tahap, pencahayaan kolam master, sedikit rotasi untuk melihat bentuk. Alat disediakan, tidak ada pilihan/tuning gear.
5. Demonstrasi langsung: scene turunan training menjalankan simulasi asli (target bidik, fase charge, nilai ideal, cast, terbang, settle). Bukan video atau gambar; menggunakan joran, senar, kambangan, kamera asli. HUD demonstrasi menjelaskan proses, dapat ulang/kembali, tidak menghitung lemparan praktik. Setelah contoh selesai dan pemain menekan Coba Sendiri, checkpoint introduction disimpan.
6. Praktik: wrapper Nila mengamati event cast dan landing sebenarnya. Ambang akurasi 0,70 m sama dengan goal latihan lama. Selisih ditampilkan berdasarkan cast_error; lebih jauh/dekat dibanding jarak target memberi saran mengurangi/menambah tenaga. Dua kesalahan beruntun memperjelas saran; keberhasilan berulang mengurangi panjang petunjuk. Bantuan tampil di area HUD yang sudah tersedia, tidak memblokir input, tidak mengubah RNG/parameter. Toggle Bantuan lama menyembunyikan feedback.
7. Satu lemparan akurat mencatat checkpoint cast. Progres sesi dapat dilanjutkan dari kartu Nila melalui Langsung Praktik; materi pengenalan bisa diulang. Tangkapan tetap tercatat seperti sebelumnya. Tidak ada nilai minimum, tidak membuka Lele, misi float berikutnya belum diimplementasikan.

## Modul

- `ui/tutorial/master_pond.gd`: latar menu dan sekolah, komposisi panorama/air/shader asli, tanpa FishingSim atau SubViewport. Refresh parameter air maksimum sekitar 20 Hz; skala mobile seperti demo. Paket showcase terisolasi lama mempertahankan fallback menu bila modul ini tidak ikut.
- `ui/tutorial/nila_intro.gd` + scene: tahap pengenalan, model asli/atlas mentor, layout transform sama untuk gambar dan hit-test. Tidak mengedit mesh atau parameter peralatan asli.
- `systems/tutorial/nila_cast_demo.gd` + `ui/tutorial/cast_demo_hud.gd`: demonstrasi dengan sim sendiri di scene terpisah (tidak menyalin aturan atau menyentuh state praktik aktif), transisi checkpoint hanya sesudah demo selesai.
- `systems/tutorial/cast_coach.gd`: observasi read-only cast; menyimpan checkpoint lewat TutorialProgress, bukan menulis FishingSim. Streak bantuan dihitung per sesi, bukan tersimpan permanen. Empat level bantuan formal lintas kemampuan belum tersedia.
- `systems/tutorial/nila_guided.gd`: turunan adapter praktik Nila, memanggil loop asli dan observer.
- `scripts/fishing_hud.gd`: hanya tambahan cabang display bagi scene yang menawarkan metode coach. Mode free practice tidak berubah.
- `tools/build_tutorial_preview.py`: allowlist aset mentor, pabrik peralatan, scene tutorial; runtime Web 4.8 lama yang sama, persistence browser diaktifkan, tidak menyertakan arena bot/showcase.
- Simpan progres: `user://tutorial_progress.json` schema v1 (tidak dimigrasi); hanya checkpoint selesai dan hasil tangkapan tersimpan. Jika keluar di tengah pengenalan, ulang dari awal. Tidak ada akun/cloud sync.

## Pengujian

- Godot import/editor dan parser, test headless seluruh `tests/check_*.gd`, data user diisolasi. Route menguji menu sekolah, kedelapan objek 3D, layout intro 4 ukuran, touch hit-test, demo aktual/replay/guard, progres, 1.942 frame deterministik setara dengan simulasi asli, tangkapan, koreksi berulang, dan kembali menu.
- Pengujian otomatis bukan validasi mutu visual atau benchmark HP nyata. Browser memerlukan WebGL2. Batas pengujian rendering dan hasil deploy harus dicatat pada laporan milestone.
- Preview hanya development untuk review; bukan rilis produksi.

## Berikutnya — setelah persetujuan pengguna

Batch 03B: membaca kambangan dan sentakan. Lanjut fight/landing berikutnya, lalu misi lima nila dan evaluasi. Tidak termasuk pekerjaan Batch 03A. Review visual mentor, framing perlengkapan, keterbacaan HP, dan sensasi casting dahulu.

## Hotfix — tombol Coba Sendiri pada Web

Laporan pengguna: tombol aktif memunculkan "Progres belum tersimpan. Coba lagi." sehingga transisi terhenti. Kegagalan terjadi di jalur penyimpanan, bukan pada hit-test tombol atau algoritma lempar. Penyebab IO browser yang persis tidak dapat ditentukan dari screenshot saja.

- Profil Web default kini memakai `localStorage` dengan key `galatama.tutorial.progress.v1`. Profil lama `user://tutorial_progress.json` dibaca jika key belum ada dan tidak dihapus/ditimpa.
- Jika browser menolak penyimpanan atau profil tidak terbaca, sesi tetap dapat dilanjutkan dengan cache memori lintas scene; UI membedakan progres sementara dari progres tersimpan. Profil tidak terbaca tidak ditimpa.
- Desktop tetap memakai file JSON dan jalur simpan sebelumnya. Tidak ada perubahan aturan unlock, skor, simulasi, aset, atau kontrol.
- Tes `check_tutorial_web_storage.gd`: 19 pemeriksaan storage browser menggunakan backend simulasi, termasuk migrasi, reload, akses ditolak, dan perlindungan schema masa depan. Tes route: 1.979 pemeriksaan termasuk input tombol Coba Sendiri yang nyata pada Control Godot; 1.942 frame simulasi identik.
- Rendering dan penyimpanan pada browser/perangkat pengguna perlu dikonfirmasi melalui review Development Preview; tes headless bukan tes WebGL2/IndexedDB/localStorage fisik.

## Hotfix kedua — daftar misi hilang saat export Web

**Akar penyebab terverifikasi:** paket `index.pck` dari hotfix sebelumnya memuat `TutorialLesson.missions = []` untuk Nila, Lele, dan Bawal meski resource sumber berisi daftar lengkap. Dengan paket tersebut, `begin("nila")` berhasil, tetapi `next_mission("nila")` kosong dan `complete_mission("nila", "introduction")` mengembalikan `ERR_INVALID_PARAMETER` (31). Tes route yang dijalankan langsung terhadap PCK lama juga gagal persis pada klik Coba Sendiri. Perbaikan storage sebelumnya tidak cukup.

- Definisi kurikulum kini menyimpan urutan misi dalam field string tunggal `mission_sequence`; getter `missions` mengembalikan PackedStringArray hasil split. Urutan, jumlah, dan aturan misi sama; tidak ada perubahan schema progres, algoritma ataupun aset.
- Tes foundation memeriksa urutan ketiga kurikulum secara eksplisit, sehingga daftar kosong tidak bisa lolos.
- Builder preview dan CI kini menjalankan ulang foundation, route, dan storage terhadap PCK hasil export dari direktori terisolasi. Build harus berhenti bila hasil ekspor tidak dapat dipakai.
- Hasil PCK khusus sekolah: 68 pemeriksaan foundation, 1.979 pemeriksaan route (termasuk klik Coba Sendiri, transisi ke praktik, progres, 1.942 frame simulasi setara) dan 19 pemeriksaan storage, semuanya lulus. Browser fisik/WebGL2 masih perlu review pengguna; pengujian PCK menggunakan Godot headless, bukan browser.

## Revisi review: praktik utuh dengan freeze
Lihat [TUTORIAL_NILA_GUIDED_LOOP.md](TUTORIAL_NILA_GUIDED_LOOP.md) untuk
perubahan alur, checkpoint per tahap, latihan terbimbing, dan tantangan.
Bagian alur praktik lempar saja di atas merupakan tahap historis sebelum revisi.
