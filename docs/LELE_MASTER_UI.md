# Tutorial Lele — Master UI Nila

- Lele menggunakan turunan `ui/tutorial/nila_intro.gd`: panel, Inter, warna emas, mentor Kak Bima, kamera model dan skala/hit-testing yang sama. Nila tidak diubah.
- Enam layar: kenalan, karakter ikan (mesh Lele), rangkaian, demonstrasi tiga keadaan, praktik tiga titik, persiapan umpan.
- Diagram penampang 2D dinamis adalah alat pengajaran, bukan pengganti scene memancing. State pengukuran berasal dari `systems/fishing/pond_depth.gd`: pemberat ukur berat, pendek menenggelamkan, panjang membuat kendur, tepat tegak.
- Saat setelan berubah, pemain harus mengukur ulang. Lulus tiap titik hanya jika state tegak. Setelah tiga titik lulus, pemain melepas pemberat ukur dan memasang umpan. Setelan akhir dikirim ke scene praktik melalui meta `lele_rig_length` setelah pemain mengonfirmasi MULAI MANCING.
- Mouse, sentuhan langsung (termasuk geser), dan keyboard: panah, Enter, Space. Tidak mengaktifkan emulasi mouse global.
- `tests/check_lele_depth_ui.gd`: 75 pemeriksaan lokal headless Godot 4.8 dengan empat ukuran viewport pada salinan uji lokal, termasuk model, input sintetis, batas navigasi dan tiga titik. CI menjalankan tes check_*.gd pada repo aktual.
- Pengujian fisik pada HP belum dilakukan.
- Jangan mengubah gameplay Nila atau deploy production.

## Kedalaman dan kelonggaran senar — gameplay

- Diagram mengikuti setelan stopper bahkan sebelum UKUR. Kurva senar didasarkan pada kelebihan panjang; sudut kambangan bertambah ketika kelebihan panjang meningkat. UKUR menjalankan animasi 0,72 detik dan baru mengizinkan lanjut saat selesai dan posisi tegak.
- Saat memancing Lele, tombol stopper +/− (atau [ / ]) mengubah 0,10 m sebelum lempar; setelan dibekukan selama lempar dan pertarungan. Kedalaman dasar berasal dari posisi jatuh aktual.
- Umpan yang terlalu dangkal memperpanjang waktu pencarian. Kedalaman ideal dan overdepth sama-sama menempatkan umpan dekat dasar. Overdepth tidak mengurangi daya tarik semata-mata, tetapi menimbulkan slack yang harus diambil ikan sebelum sinyal kambangan, getaran kuat dan kesempatan sentak. Jendela makan tidak diperpanjang. Sentakan sebelum sinyal cukup gagal karena slack; sentakan terlambat memiliki kualitas kait lebih rendah.
- Kurva 3D leader, riak, ketukan dan HUD menggunakan state simulasi, tanpa solver fisika baru. Parameter kecepatan ambil slack 0,55–1,25 m/detik dan ramp sinyal 0,15 detik merupakan tuning gameplay, bukan angka hasil pengukuran biologi; kurva geometris adalah pendekatan ringan, bukan catenary/integrasi tali eksak.
- Pengujian lokal Godot 4.8: 14 skrip regresi exit 0 tanpa error; UI 111, gameplay kedalaman Lele 77, depth 1557, Nila challenge 560 pemeriksaan, semuanya tanpa kegagalan. Pengujian rendering browser dan perangkat HP masih terpisah.

## Klarifikasi visual dan HUD Lele

- Diagram pengukuran menggunakan mesh kambangan merah–kuning–hijau identik dengan rig Nila/Lele melalui `FishingTackleFactory.make_training_float`, serta model pemberat dan kail dari factory detail. Satu atlas 640×256 dengan world terpisah dan transparan dirender satu kali; tidak menambah render pass kontinu pada HP. Stopper digambar sebagai komponen terpisah dan memiliki label penunjuk.
- Acuan pengukuran sekarang ujung merah antena yang sedikit terlihat di atas air; batas cat kuning–hijau bukan aturan universal. Setelan pendek menurunkan kambangan, setelan panjang memiringkan dan melengkungkan senar. Semua kelulusan memakai `PondDepth.plumb_state` dan toleransi yang sudah ada. Measured depth, tuning, peluang makan, input dan algoritma gameplay tidak berubah dalam batch UI ini.
- Nama kolam dan ikan hasil tangkapan berasal dari `FishingSim.species_name()`; panel Kak Bima memakai koordinat HUD 1280×720 di bawah header, bukan Label terpisah di atas judul. Hasil tantangan menampilkan nomor percobaan yang benar, jumlah Lele tertangkap dan evaluasi akhir; target latihan acak Nila disembunyikan pada rute Lele. Background arena yang sudah ACC tetap digunakan.
- Tes lokal Godot 4.8: 15 skrip headless lulus; 151 pemeriksaan UI Lele, 77 gameplay kedalaman dan 560 Nila challenge. `tests/render_lele_depth.gd` adalah pemeriksaan khusus renderer native (membutuhkan display), bukan tes headless; memeriksa warna mesh float, transparan, pemberat/kail dan tiga tampilan kedalaman. Pengujian fisik HP belum dilakukan.

## Kalibrasi pengukuran dan persiapan umpan

- Acuan visual memakai jenis float yang sudah ACC, diasumsikan sudah diseimbangkan dengan pemberat biasa sehingga yang terlihat hanya sedikit ujung antena. Pose ideal menempatkan ujung merah 7 piksel di atas permukaan pada skala referensi UI; angka piksel merupakan ilustrasi diperbesar, bukan tinggi empiris atau ukuran sebenarnya. Rangkaian terlalu pendek menenggelamkan ujung, terlalu panjang membuat float naik/miring hingga rebah dan leader kendur. Kelulusan tetap memakai toleransi ±0,03 m dari PondDepth; tidak menambah tuning ikan.
- Model `FishingTackleDetailFactory.create_depth_plummet` adalah pemberat ukur tipe clip-on dengan dasar datar dan kail terjepit. Titik dasar model berada pada lantai kolam saat pengukuran selesai. Senar berakhir pada mata kail. Pemberat ukur berbeda dari pemberat kecil pada rangkaian memancing.
- Setelah titik 1–3 diterima, tahap 6 memperlihatkan rangkaian diangkat. Urutan aksi wajib: LEPAS PEMBERAT UKUR → PASANG UMPAN → MULAI MANCING; stopper tidak dapat diubah pada tahap tersebut. Ini adalah interaksi pengajaran visual, bukan sistem inventaris/pemberat dinamis di runtime; mekanika memancing Lele dan Nila dipertahankan.
- Atlas transparan sekali render berisi float, pemberat biasa, kail, plummet dengan kail, serta umpan; tidak ada SubViewport tambahan di scene memancing.
- Referensi teknik: https://www.anglingdirect.co.uk/community/daves-plumbing-depth/ dan https://www.anglingtimes.co.uk/advice/rigs/how-to-plumb-the-depth-when-floatfishing-a-waggler/. Prinsip plummet menempel di dasar dan hanya ujung float terlihat berlaku pada rig yang telah diseimbangkan; berat serta daya apung sebenarnya bergantung alat.
- Tes native `tests/render_lele_depth.gd` menangkap tiga kondisi ukur dan tiga langkah persiapan; headless menguji titik sambungan, dasar, antena, toleransi, urutan aksi, kontrol dan transisi. Tes Web dan HP dilaporkan secara terpisah.
