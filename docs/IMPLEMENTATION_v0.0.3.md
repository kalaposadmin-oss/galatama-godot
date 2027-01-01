# GALATAMA v0.0.3 — Implementasi algoritma dan checkpoint

Tanggal: 31 Desember 2026  
Status: prototipe internal, perlu playtest nyata.  
Acuan desain: GALATAMA_FISHING_MECHANICS_SPEC.md v0.4-draft.

## Alur simulasi

```mermaid
flowchart TD
    A[Bidik dan ayun] --> B[Lintasan gravitasi]
    B --> C[Kambangan stabil]
    C --> D[Ikan mendekat dan menguji]
    D --> E{Umpan dibawa?}
    E -->|Menolak| C
    E -->|Tarikan menetap| F[Sentak diterima]
    F --> G[Hitung gaya ikan dan senar]
    G --> H{Kondisi ikan dan senar}
    H -->|Lari atau pulih| G
    H -->|Lelah dan dekat| I[Serok dan angkat]
    H -->|Putus atau kait lepas| J[Hasil gagal]
    I --> K[Hasil timbang]
```

Timestep 1/60 detik. Input mengatur bidik, tenaga, drag, arah joran dan kecepatan reel. Renderer serta HUD membaca keadaan tersebut. Tidak ada progress otomatis menuju tangkapan.

## Perilaku individu

| Pola | Durasi uji umpan (detik) | Sinyal mantap | Lari khas |
|---|---:|---|---|
| Pencicip | 1,8–3,1 | Beberapa nip kecil, turun | Lari pendek, jeda |
| Penarik pelan | 1,0–2,0 | Turun lebih perlahan | Menyelam dan menjaga tekanan |
| Pelari samping | 0,9–2,1 | Gerak lateral | Melintas, berbalik |
| Penyembur kuat | 0,6–1,5 | Turun lebih cepat | Lari kencang, semburan ulang |

Angka merupakan pilihan tuning permainan. Profil bukan kategori ilmiah nila. Profil dipilih dari shuffled bag; bobot diundi terpisah antara 0,40–1,55 kg dengan sebagian lebih besar. Daya dorong dipengaruhi profil, variasi individu dan sebagian korelasi berat. Massa memengaruhi percepatan. Stamina berkurang lebih cepat saat ikan mengerahkan tenaga melawan tekanan, dan dapat pulih ketika tekanan hilang. Fase gerak ikan dipilih bergantian antara lari, samping, menyelam, mendekat dan pulih. Batas kolam mencegah renang tanpa batas.

Satu cast dapat ditolak dan menunggu lagi; spot yang teduh memberi waktu tunggu berbeda. Arus ringan ditentukan saat sesi dibuat dan memberikan drift berkelanjutan.

## Satu sumber kebenaran sentakan

`can_strike()` adalah fase bite dan waktu belum kedaluwarsa. Saat taste berubah menjadi bite, simulasi langsung menerapkan gerakan kambangan mantap pada pembaruan itu. HUD memakai fungsi identik. Sentak ditekan (pointer-down atau Space-down), langsung memproses kaitan. Tidak ada delay awal tetap. Durasi awal profil 4,5–5 detik. Kualitas kait turun bila terlambat. Sentak terlalu dini atau setelah waktu habis memunculkan penjelasan gagal.

## Senar, drag, ikan

Semua koefisien di bawah satuan efektif permainan, perlu disetel melalui playtest.

```
jarak = |ikan - ujung_joran|
ekstensi = max(0, jarak - panjang_senar)
tegangan_mentah = max(0, 22 * ekstensi + 1,1 * kecepatan_radial)
tegangan = penyaringan(tegangan_mentah)
drag = 4,3 / 5,9 / 8,2 sesuai pilihan
payout = clamp(0,89 * (tegangan - drag), 0, 2,75)
reel_rate = input * 1,02 * clamp(1 - tegangan/17, 0,24, 1)
panjang_senar += (payout - reel_rate) * dt
percepatan_ikan = (daya_renang - tekanan_senar + hambatan_air) / massa
```

Joran melengkung dan ujungnya tertarik searah beban. Menarik reel saat spool masih melepas senar mengurangi keluaran bersih, menaikkan beban dan menambah keausan menurut kerja yang berlawan (produk reel_rate dan payout). Model keausan disetel untuk mengajarkan bermain dengan drag, bukan klaim berapa detik senar nyata akan aus. Beban melewati 12,5 terlalu lama atau keausan 100% menyebabkan putus. Kelonggaran berulang yang bertahan dapat melepaskan kait. Semakin lemah kaitan, semakin pendek toleransi. Pemain dapat mengubah drag atau mengambil/menyediakan senar melalui reel dan gerak joran.

Model hasil timbang menggunakan ikan yang sama sampai masuk jaring; bukaan serok dibantu ketika ikan sudah lelah, dekat, dangkal dan sedang pulih. Fish pose, bobber dan hook tetap berhubungan. Saat terangkat kamera inset dipakai untuk memperlihatkan sisi ikan.

## Actual dan rencana

| Fitur | Aktual |
|---|---|
| Bidik langsung dan joystick | Ada |
| Kontrol dua jempol, putar reel | Ada, perlu uji perangkat sentuh |
| Parabola casting, percikan, senar | Ada, kurva/simulasi pendekatan |
| Zoom kambangan, cue dan input sinkron | Ada |
| Empat profil dan perlawanan | Ada |
| Berat, inersia, daya sembur, stamina | Ada |
| Drag 3 setelan, risiko putus/lepas | Ada |
| Air transparan terbatas, riak ikan | Shader ada, visual GPU belum diperiksa |
| Net dengan ikan kontinu, trophy view | Ada, serok berbantuan |
| Target latihan dan catatan | Ada, 12 terakhir selama sesi |
| Poin, perlengkapan, galatama, online | Ditunda |
| Simulasi tali penuh, tangan, serok manual | Perlu pengembangan |
| APK, EXE, pengujian HP | Belum |

## Kalibrasi yang dilakukan

- Godot 4.8 headless membuka scene utama. Satu alur terintegrasi menempatkan bidikan touch, melakukan cast, menerima sentak tepat ketika fase bite pertama muncul, merespons perlawanan, serok dan mendapatkan hasil nila 1,27 kg. Kamera hasil aktif dengan ikan yang sama. Tombol ulang serta buku catatan dibuka/ditutup.
- Simulasi dengan 32 seed dan variasi jarak. Pengendali otomatis membaca indikator setiap 24 frame (0,4 detik), melepaskan reel ketika drag atau beban tinggi dan kembali menggulung ketika aman. Berhasil 32/32; rata-rata perlawanan sukses sekitar 24,2 detik.
- Pembanding pada 32 seed sama terus menggulung saat fight, namun tetap menyentak pada cue dan menyerok saat tersedia. Berhasil 4/32; sebagian besar gagal karena kondisi senar. Tidak dimaksudkan menjamin pemain baru menang; ini hanya bukti awal bahwa keputusan mengubah hasil.
- Belum ada verifikasi visual GPU/headless hanya memeriksa logika/node. Tanpa uji orang sungguhan, ketepatan tampilan shader, rasa berat, kesulitan dan kenyamanan gesture belum dapat disimpulkan.

## Uji manual berikutnya

1. Lempar 10 kali dengan jarak dan tenaga berbeda; amati lengkung dan percikan.
2. Baca empat jenis sinyal. Tekan sentak saat pertama kali tanda mantap tampak; tidak boleh perlu tekan ulang.
3. Main dengan drag Normal, lepas reel ketika spool membayar senar. Rasakan ikan lari dan kesempatan menggulung.
4. Coba tekan reel terus; lihat peringatan kondisi senar sebelum putus. Catat bila terlalu kejam.
5. Uji Longgar dan Ketat; cek tradeoff, arah joran, serta pump and reel.
6. Pastikan hasil nila memperlihatkan tubuh 3D, nama dan kg, tanpa gambar tempel.
7. Buka catatan sesi; bandingkan variasi pola, spot, durasi dan rekor.
8. Main di HP landscape nyata: ukuran inset, dua jempol, gesture searah jarum jam, fokus kembali, FPS, suhu dan penggunaan baterai.

Jangan memulai sistem ekonomi atau banyak jenis ikan sebelum loop ini dinilai menarik oleh pemancing nyata.


## Catatan performa v0.0.3

- Langkah fisika ikan tetap pada 60 Hz. Pembuatan ulang mesh joran/senar dipindahkan ke `_process`, satu kali per frame yang dirender.
- Kamera inset memakai SubViewport 320×180 tanpa MSAA dan pembaruan bertahap 12 Hz saat aktif.
- Segmen mesh joran/senar dikurangi; shader air menggunakan dua gelombang utama dan operasi spekular lebih ringan.
- MSAA pada scene utama dimatikan. Web export memakai ETC2 yang telah dibutuhkan oleh preset perangkat.
- Validasi headless memeriksa impor dan startup scene. Performa pada perangkat Android fisik masih perlu diukur.
