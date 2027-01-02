# Tutorial Nila — alur praktik berpemandu (revisi Batch 03A)

Keputusan setelah review pengguna: Coba Sendiri bukan latihan bebas. Pemain
menjalankan satu putaran memancing lengkap dengan instruksi di waktu yang tepat,
freeze pembelajaran, dan retry tahap saja. Peraturan ini hanya untuk scene
`nila_guided.tscn`; demo awal dan FishingSim asli tidak diubah.

## Implementasi
- Pengenalan alat dan contoh lempar singkat tetap ada sebelum praktik.
- Bidik lingkaran hijau tetap di (−1,5 m, 0, −6 m). Skor awal
  100 × (1 − jarak / 3,5 m), dibatasi 0–100; lulus ≥80% (jarak ≤0,70 m).
  Bidikan dan titik jatuh harus lulus masing-masing. Target ini khusus sekolah,
  bukan akurasi fisika atau tuning game. Nilai dapat ditinjau setelah playtest.
- Saat bidikan tepat, freeze; lanjutkan dan gunakan AYUN asli. Jika titik jatuh
  meleset, ulangi lemparan tanpa mengulang pengenalan/bidikan.
- Saat jatuh tepat, freeze untuk mengenalkan zoom. Lanjutkan menunggu,
  freeze pada kedutan nyata pertama dan pada `can_strike()`; AMATI bukan SENTAK
  ketika kedutan belum menetap. Sentak terlalu dini memakai failure simulator
  asli lalu mengembalikan checkpoint setelah umpan jatuh.
- Revisi review pengguna: tiga bagian praktis (bidik/lempar, baca kambangan,
  sentak sampai serok). Freeze terakhir pada kesempatan sentak yang valid;
  setelah SENTAK, fight, perubahan drag, kesempatan serok dan animasi angkat
  ikan berjalan kontinu tanpa freeze tambahan atau tombol LANJUT. Petunjuk
  Kak Bima tetap tersedia pada judul bagian yang sama; HUD asli memberi
  tanda beban/drag dan SEROK. Kesempatan serok dapat datang dan pergi menurut
  kondisi asli ikan. Misi fight baru dicatat ketika pendaratan benar-benar
  dimulai. Putus/lepas mengulang checkpoint awal fight, bukan lemparan.
  Semua perintah reel, drag dan serok menggunakan input serta simulator asli.
- `FishingCheckpoint` menyalin variabel simulator dan RNG hanya dalam memori.
  Timer bite, gerak ikan, air dan waktu simulasi berhenti selama freeze;
  kontrol lanjut/serok/sentak dan pause tetap dapat menerima input.
- Pemandu memberi koreksi sesuai kegagalan, lebih spesifik setelah kesalahan
  kedua; tutorial tidak mengubah kekuatan ikan, senar, drag atau stamina.
- Berhasil serok → 1 tangkapan latihan terbimbing (bantuan normal, tanpa freeze)
  → tantangan lima nila memakai simulator asli, tanpa freeze antaraksi.
- Evaluasi sementara 100 poin: akurasi lempar 25, kualitas sentak 20,
  waktu fight aman 25, pendaratan 15, efisiensi percobaan per tangkapan 15.
  Nilai dihitung rata-rata per tangkapan; skor tidak menjadi gerbang lulus.
  Pencapaian lima nila membuka status Lele, tetapi modul Lele masih belum tersedia.
- `tutorial_progress.gd` menyimpan misi dan jumlah tangkapan; field opsional
  challenge_score_total menjaga kompatibilitas save lama. Challenge dapat
  dilanjutkan setelah keluar (akumulasi tangkapan, bukan ikan aktif). Jika keluar
  di tengah panduan, misi tersimpan tetapi putaran fisik dimulai kembali;
  checkpoint exact hanya berlaku selama sesi. Kelas yang sudah selesai dapat
  mengulang panduan tanpa mereset nilai. Penyimpanan tetap lokal perangkat.
- Belum ada voice-over, buku evaluasi terperinci per kemampuan, atau contoh ulang
  otomatis pada kesalahan ketiga. Petunjuk dan ambang awal perlu playtest.
- HUD mempertahankan kamera/kolam/tombol asli. Overlay kecil memakai koordinat
  acuan 1280×720, satu sumber rectangle untuk gambar dan area klik.
  Tidak ada SubViewport baru, perubahan mesh atau shader.

## Pengujian
`tests/check_guided_lesson.gd` menguji actual touch/mouse/space, fixed target,
freeze jam/RNG, retry cast/float/fight, sentak asli, fight dan drag tanpa jeda,
reel keyboard, serok touch dan animasi pendaratan kontinu,
latihan dan tantangan lima nila, nilai, unlock. Uji ulang PCK wajib karena bug
serialisasi resource ekspor sebelumnya. Tes route lama tetap memeriksa 1.942
frame sim identik pada jalur praktik lama; tidak digantikan oleh dummy.
Tes headless bukan pengukuran GPU HP fisik.

## Revisi tantangan lima karakter (review 2 Januari 2027)
Tantangan tidak lagi memilih acak dari empat profil latihan biasa. Resource
`resources/tutorial/nila_challenge_profiles.gd` menentukan urutan berdasarkan
jumlah ikan yang **berhasil diangkat**. Satu kegagalan tidak mengganti slot.
Variasi RNG berat, waktu, arah dan gerak tetap aktif di dalam setiap slot.

| Urutan | Karakter | Berat awal | Bukti mekanik |
|---|---|---|---|
| 1 | Nila pemula | 0,40–0,60 kg | 1 kedutan, jendela 2,5–3,2 dtk, stamina rendah |
| 2 | Nila pencicip | 0,55–0,80 kg | 5 kedutan kecil, minimal satu siklus mencicip lalu pergi; jendela 1,55–2,05 dtk |
| 3 | Nila berat | 1,35–1,65 kg | tarikan dalam, kekuatan/stamina tinggi, drag ketat berisiko aus/putus |
| 4 | Nila gesit | 0,72–0,98 kg | tarikan samping, lari pendek berulang, jendela 0,95–1,35 dtk |
| 5 | Nila licik | 0,95–1,25 kg | 4 kedutan, siklus palsu, jendela 0,90–1,30 dtk, kombinasi lari/samping/selam |

Rentang merupakan tuning prototipe, bukan fakta biologis. Sentak sebelum
`can_strike()` tetap gagal melalui simulasi asli. Tidak ada freeze pada
tantangan. Hanya parameter encounter dari kelas yang diinjeksikan ke FishingSim;
algoritma drag, tegangan, putus, gerak ikan, reel, landing dan profil bebas
tetap sama ketika parameter opsional kosong.

Pemain yang sudah lulus dapat menekan **ULANG TANTANGAN** pada kartu Nila
untuk melihat kelima karakter sejak awal, tanpa mereset kelulusan Lele atau
rekor. Replay memiliki progres sesi (jika keluar, ulang dari ikan pertama);
nilai akhirnya dapat meningkatkan best score, tidak menurunkannya. Progres
tantangan pertama yang sudah tersimpan tetap dilanjutkan berdasarkan hitungan.

Pengujian `check_nila_challenge.gd`: 10 seed per karakter, dengan driver
teknik tepat semua 50 tangkapan berhasil; drag ketat + terus menggulung membuat
10/10 nila berat gagal senar dibanding 0/10 nila pemula. Ini tes deterministik
headless, bukan jaminan keberhasilan pemain atau performa HP fisik.
