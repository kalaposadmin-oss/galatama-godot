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
