# GALATAMA — Final Specification Tutorial Nila

> Update Batch 03A: pengenalan Kak Bima dan perlengkapan 3D, demonstrasi lempar asli, praktik lempar adaptif dan checkpoint introduction/cast sudah diimplementasikan. Misi membaca kambangan, sentakan, fight, serok, tantangan lima ikan dan evaluasi masih rencana. Lihat [Batch 03A](TUTORIAL_BATCH_03A.md).

**Versi:** 1.0  
**Status:** Spesifikasi desain disetujui; implementasi sebagian hingga Batch 03A
**Engine:** Godot 4.8  
**Repository:** kalaposadmin-oss/galatama-godot  
**Branch target:** codex/architecture-refactor

Dokumen ini mengunci rancangan pengalaman Tutorial Nila dan batas teknis implementasinya. Ini adalah spesifikasi, bukan klaim bahwa fitur tutorial, pemandu, evaluasi, atau penyimpanan progres sudah tersedia di build.

## 1. Tujuan dan prinsip desain

Tutorial Nila adalah pelajaran pertama dalam jalur belajar GALATAMA. Pemain belajar melalui praktik di kolam, dengan pemandu pemancing muda bernama Kak Bima yang memberi bantuan adaptif.

Lima kemampuan yang diajarkan:
1. Mengarahkan dan melempar umpan.
2. Membaca gerakan kambangan.
3. Menentukan waktu sentakan.
4. Mengendalikan ikan saat fight.
5. Mendaratkan ikan menggunakan serok.

Prinsip:
- Belajar melalui tindakan, bukan membaca instruksi panjang.
- Pemandu menyesuaikan bantuan terhadap kemampuan pemain.
- Bantuan tidak mengubah simulasi, peluang sambaran, kekuatan ikan, atau parameter alat.
- Pemain boleh meminta bantuan, mematikan petunjuk otomatis, mengulang misi, dan melanjutkan tanpa nilai minimum.
- Tutorial tidak boleh mengganggu kontrol, kambangan, atau performa perangkat.

## 2. Persiapan perlengkapan

Untuk Tutorial Nila, perlengkapan telah disiapkan otomatis: joran, reel, senar, kail, pemberat, kambangan, umpan, dan kedalaman awal.

Pemain boleh melihat informasi alat, tetapi tidak perlu memilih atau mengubah perlengkapan pada tahap ini. Pemilihan alat lengkap menjadi materi tahap Bawal; pengaturan kedalaman menjadi materi Lele.

## 3. Pemandu adaptif

### 3.1 Perilaku bantuan

Pemandu mempunyai empat tingkat bantuan per kemampuan, bukan satu level global:

| Tingkat | Nama | Perilaku |
|---|---|---|
| 1 | Mengajari | Penjelasan dan demonstrasi lebih lengkap untuk kemampuan yang belum dikenal |
| 2 | Membimbing | Petunjuk singkat ketika pola kesalahan mulai terlihat |
| 3 | Mengamati | Tidak memberi petunjuk rutin; membantu jika diminta atau kesulitan berulang |
| 4 | Mandiri | Tidak memberi petunjuk otomatis selama permainan normal |

Contoh profil pemain: lemparan dapat berada di Mandiri, membaca kambangan di Membimbing, sentakan di Mengajari, fight di Mengajari, dan serok di Mengamati.

### 3.2 Cara adaptasi

Gunakan aturan deterministik berbasis event dan riwayat tindakan permainan. Tidak diperlukan AI generatif runtime.

Sinyal yang boleh diamati:
- Hasil lemparan dan selisih dari titik bidik.
- Sentakan ketika belum ada sambaran yang valid.
- Sambaran terlewat.
- Keberhasilan sentakan pada jendela yang valid.
- Menggulung saat tegangan tinggi atau ketika ikan sedang menarik.
- Senar terlalu kendur terlalu lama.
- Percobaan serok sebelum ikan berada dalam kondisi yang layak.
- Keberhasilan berulang pada kemampuan yang sama.

Aturan adaptasi:
- Jangan menurunkan atau menaikkan bantuan karena satu kesalahan tunggal.
- Gunakan beberapa percobaan atau pola berulang sebelum mengubah tingkat bantuan.
- Beri penguatan positif ketika pemain berhasil.
- Setelah pemain konsisten berhasil, kurangi petunjuk otomatis.
- Kesalahan baru pada kemampuan lain tidak boleh menaikkan bantuan untuk semua kemampuan.
- Pemain dapat meminta bantuan manual kapan saja.
- Pemain dapat mematikan petunjuk otomatis; bantuan manual tetap tersedia jika pengaturan mengizinkan.

### 3.3 Batas dialog

- Dialog pendek, relevan dengan kejadian, dan tidak berulang tanpa alasan.
- Jangan menutupi kambangan, garis senar, ikan, indikator tegangan, atau kontrol.
- Jangan menghentikan atau memperlambat simulasi.
- Jangan mengunci input.
- Pada saat bite window, sentakan, atau fight kritis, hindari dialog panjang. Umpan balik dapat diberikan sesudah kejadian.
- Dialog dapat dilewati dan petunjuk terakhir dapat dibuka kembali.

Contoh:
- Lemparan terlalu jauh: “Coba kurangi sedikit tenaganya.”
- Sentakan terlalu cepat: “Tadi baru gerakan kecil. Tunggu sampai tarikannya lebih mantap.”
- Tegangan tinggi: “Jangan digulung terus. Beri ikan sedikit senar.”
- Pemain berhasil: “Bagus. Kamu mulai bisa membaca tarikannya.”

## 4. Demonstrasi: kombinasi langsung dan jendela kecil

Keputusan desain: gunakan kombinasi dua mode.

### 4.1 Demonstrasi langsung di kolam
Dipakai untuk:
- Mengarahkan dan melempar umpan.
- Gerakan joran saat sentakan.
- Mengendalikan ikan.
- Mengarahkan ikan ke serok dan pendaratan.

Demonstrasi harus menggunakan objek visual yang sesuai dengan dunia permainan dan tidak mengubah state simulasi aktif.

### 4.2 Jendela demonstrasi kecil
Dipakai untuk:
- Membandingkan gerakan kambangan.
- Memperjelas perbedaan gerakan kecil dan sambaran.
- Memperlihatkan aliran tegangan/drag atau detail yang sulit dilihat dari kamera utama.

Jendela:
- Berukuran kecil dan ditempatkan di area aman UI.
- Dapat ditutup, dilewati, atau diputar ulang.
- Tidak menutupi kambangan utama, joran, senar, indikator penting, maupun kontrol sentuh.
- Menggunakan animasi ringan; hindari viewport 3D tambahan yang terus berjalan.
- Tidak menjalankan salinan simulasi gameplay yang dapat menghasilkan state berbeda.

### 4.3 Pemetaan demonstrasi

| Materi | Bentuk |
|---|---|
| Lemparan | Langsung di kolam |
| Gerakan kambangan | Jendela animasi kecil |
| Sambaran ikan | Kombinasi keduanya |
| Sentakan | Langsung di kolam |
| Tarikan dan drag | Kombinasi keduanya |
| Menyerok | Langsung di kolam |

## 5. Alur misi

### Misi 0 — Pengenalan lapak dan alat
Pemandu menyambut pemain dan memperkenalkan satu set perlengkapan yang sudah siap. Pemain dapat melihat nama/fungsi alat. Tidak ada pilihan komponen pada misi ini.

Contoh dialog: “Kita mulai dari nila. Set alat sudah siap. Hari ini kamu belajar membaca kambangan dan mengendalikan ikan.”

### Misi 1 — Menguasai lemparan
Pemain memilih arah/titik bidik, mengatur tenaga lempar, melepaskan lemparan, lalu mengamati umpan jatuh dan kambangan stabil.

Pemandu memberi bantuan bila pemain belum memahami kontrol, terus memakai tenaga maksimum, atau berulang kali melempar jauh dari target. Jangan menghukum pemain hanya karena satu lemparan tidak akurat.

Evaluasi: kemampuan menggunakan kontrol lempar dan mengarahkan umpan. Akurasi dinilai secara proporsional terhadap target latihan.

### Misi 2 — Membaca kambangan
Pemain diperlihatkan tiga keluarga tanda:
1. Getaran kecil.
2. Gerakan mencicipi/menguji umpan.
3. Tarikan atau tenggelam yang lebih mantap.

Ini pola pengajaran, bukan urutan wajib yang harus selalu dimainkan ikan. Perilaku ikan tetap bervariasi dan bersumber dari simulasi. Menunggu adalah tindakan yang sah; jangan menghukum pemain karena tidak menyentak setiap gerakan.

Evaluasi: membedakan gerakan yang belum layak disambut dan tanda sambaran yang valid, termasuk sambaran yang terlewat.

### Misi 3 — Ketepatan sentakan
Pemain belajar bahwa sentakan terlalu cepat, tepat, atau terlambat menghasilkan konsekuensi berbeda. Validasi sentakan harus memakai state dan bite window dari FishingSim, bukan timer tutorial duplikat.

Pemandu memberi umpan balik setelah kejadian agar tidak mengalihkan perhatian saat jendela sentak aktif.

Evaluasi: ketepatan keputusan dan hasil hooking berdasarkan state simulasi.

### Misi 4 — Mengendalikan ikan
Pemain berlatih menggulung ketika kondisi memungkinkan, memberi senar ketika ikan menarik kuat, mengelola tegangan, menggunakan drag, mengarahkan dan mengangkat/menurunkan joran, serta menghindari senar terlalu kendur.

Pemandu membaca state tegangan dan tindakan reel. Pemandu hanya memberi informasi. Jangan mengubah kekuatan ikan, stamina, drag, kekuatan senar, atau tingkat kesulitan untuk menolong pemain.

Evaluasi: pengelolaan tegangan, keputusan reel, slack, dan kendali fight.

### Misi 5 — Menyerok
Pemain membawa ikan mendekat dan menyerok ketika posisi/kondisi valid. Pemandu memberi saran jika pemain mencoba terlalu cepat. Keberhasilan ditentukan oleh aturan landing yang sudah ada, bukan oleh tutorial.

Evaluasi: keputusan waktu serok dan keberhasilan pendaratan.

## 6. Tantangan akhir — lima ekor nila

Setelah lima misi pembelajaran, pemain mengikuti praktik akhir: mendaratkan lima ekor nila.

- Pemandu tidak memberi instruksi rutin.
- Petunjuk otomatis tetap dapat muncul jika pemain menunjukkan kesulitan berulang dan bantuan aktif.
- Bantuan manual selalu dapat diminta.
- Variasi profil, berat, dan perilaku ikan tetap memakai FishingSim yang ada.
- Tidak ada manipulasi peluang sambaran atau tingkat kesulitan untuk mencapai target.

### 6.1 Variasi perilaku tantangan nila

Implementasi tantangan menyediakan sepuluh pola perilaku berbasis data. Setiap karakter nila memiliki bobot pemilihan sendiri; pemilihan memakai RNG simulasi agar bisa diuji ulang dengan seed. Dua pola terakhir tidak dipilih lagi secara berurutan. Ini berlaku untuk mode tantangan sekolah, sementara latihan bebas tetap menggunakan pola lama.

| Pola | Ciri yang terlihat | Respons simulasi |
|---|---|---|
| Kedutan beruntun | Beberapa sentuhan dengan jeda tidak rata | Tarikan ringan sampai menetap |
| Kedutan lalu jeda | Dua tanda berjauhan | Ada waktu tenang sebelum sambaran |
| Tipuan lalu kembali | Satu sentuhan kecil, umpan belum dibawa | Siklus cicip palsu sebelum ikan kembali |
| Kambangan terangkat lalu turun | Kambangan naik pada tanda kecil | Angkat singkat, lalu tarikan menetap |
| Tarikan turun perlahan | Satu tanda yang berkembang pelan | Tarikan lebih dalam dan lambat |
| Kambangan bergeser | Tanda bergerak ke samping | Gerak dan arah tarik lebih menyamping |
| Sentuhan cepat | Satu tanda ringkas yang jelas | Sambaran bergerak lebih cepat |
| Tarikan dalam | Tanda tunggal yang lebih kuat | Tarikan lebih dalam; profil berat tetap menentukan kekuatan fight |
| Dua kedutan lalu lari | Dua sentuhan cepat | Awal fight cenderung menyamping |
| Diam lalu menyambar | Tanda datang mendekati akhir fase cicip | Angkat pendek sebelum tarikan menetap |

Pola mengatur urutan dan amplitudo kedutan, gerak naik/geser kambangan, kedalaman serta kecepatan gerak sambaran, dan pilihan gerak awal yang tersedia pada profil ikan. Berat, tenaga fight, stamina, rentang jendela sentak dan aturan senar tetap di profil ikan/simulasi. Pola hanya memilih gerak yang sudah ada pada daftar gerak karakter ikan.

Pola merupakan variasi yang bisa dipelajari, bukan gerakan tanpa petunjuk. Satu pola tidak boleh membuat sentakan valid jadi tidak adil atau mengubah peluang hooking di luar aturan `FishingSim`.

Lima ekor adalah target tantangan, bukan syarat untuk mengulang tutorial. Jika pemain keluar sebelum selesai, progres tantangan sebaiknya dapat dilanjutkan.

## 7. Evaluasi akhir

Bobot awal:

| Aspek | Bobot |
|---|---:|
| Akurasi lemparan | 15% |
| Membaca kambangan | 25% |
| Ketepatan sentakan | 20% |
| Mengendalikan ikan | 25% |
| Pendaratan | 15% |
| **Total** | **100%** |

Kategori:
- 90–100: Sangat mahir
- 80–89: Mahir
- 65–79: Cukup memahami
- Di bawah 65: Masih perlu latihan

Nilai merupakan umpan balik, bukan gerbang progres. Nilai di bawah 80 tidak boleh memaksa pemain mengulang dan tidak boleh mengunci Tutorial Lele.

Evaluasi harus menampilkan alasan dan saran yang dapat dilakukan, bukan hanya angka. Bobot adalah konfigurasi awal untuk playtest dan boleh dikalibrasi tanpa mengubah aturan gameplay.

## 8. Buku catatan memancing

Buku catatan menyimpan materi yang telah dibuka:
- Karakteristik nila dalam konteks kolam tutorial.
- Pola sambaran yang sudah dipelajari.
- Teknik kedalaman (ditandai sebagai materi lanjutan bila belum diajarkan).
- Teknik sentakan.
- Cara mengendalikan ikan.
- Perlengkapan yang dipakai pada pelajaran.
- Rekor dan hasil tangkapan.
- Saran/evaluasi yang pernah diperoleh.

Jangan menyajikan angka teknis alat atau klaim biologis yang belum ditetapkan sebagai fakta universal. Informasi harus merujuk pada konfigurasi kolam/game yang dipakai.

## 9. Batas teknis implementasi Godot

### 9.1 Sumber kebenaran
- FishingSim tetap satu-satunya sumber kebenaran state dan aturan gameplay.
- Tutorial membaca signal/event atau snapshot state yang disediakan sistem inti.
- UI dan pemandu tidak boleh mengubah state ikan, bite window, hooking, fight, drag, line wear, atau landing secara langsung.
- Jangan menduplikasi algoritma casting, bite detection, hooking, fight, reel/drag, atau landing di sistem tutorial.

### 9.2 Modul yang disarankan
Nama berikut adalah tanggung jawab logis; tidak harus menjadi satu file per kelas jika ukuran dan coupling tidak membenarkannya.

| Modul | Tanggung jawab |
|---|---|
| TutorialManager | Tahap, misi aktif, progres dan resume |
| GuideController | Tingkat bantuan per kemampuan dan pemilihan momen bantuan |
| GuideDialogue | Dialog, antrean, cooldown, skip/replay |
| DemoController | Menampilkan demonstrasi langsung/jendela animasi |
| TutorialEvaluator | Mengumpulkan metrik dan menghitung hasil |
| FishingJournal | Materi belajar, catatan, rekor dan ringkasan |
| FishingSim | State dan aturan gameplay authoritative |

Komunikasi melalui signal/event bertipe atau API kecil. Hindari ketergantungan langsung antar-HUD dan simulasi.

### 9.3 Data dan konfigurasi
Simpan data yang perlu dituning dalam Resource/config bertipe:
- Dialog per misi dan kondisi.
- Ambang adaptasi serta jumlah bukti sukses/gagal.
- Cooldown dan prioritas dialog.
- Bobot evaluasi.
- Target lima ikan.
- Layout/posisi aman jendela demonstrasi.

Jangan menyimpan aturan yang tidak perlu dituning sebagai konfigurasi hanya demi abstraksi. Nilai awal harus terdokumentasi dan tidak mengubah parameter FishingSim.

### 9.4 Penyimpanan progres
Simpan:
- Misi terakhir dan status selesai.
- Hasil tantangan lima nila.
- Tingkat bantuan per kemampuan.
- Preferensi bantuan otomatis.
- Catatan belajar yang terbuka.
- Rekor tutorial.

Penyimpanan harus versioned agar perubahan format ke depan dapat dimigrasikan. Jangan menyimpan state simulasi ikan aktif kecuali fitur resume sesi penuh memang dirancang terpisah. Jika pemain keluar di tengah fight, tentukan transisi yang aman dan konsisten.

### 9.5 Performa dan UX
- Tidak ada simulasi kedua untuk demonstrasi.
- Jendela demonstrasi memakai animasi ringan atau sprite/animasi UI; tidak memakai SubViewport aktif terus-menerus tanpa kebutuhan.
- Dialog tidak memicu rebuild HUD mahal setiap frame.
- Input HP landscape dan desktop tetap menggunakan jalur input game yang sama.
- Area sentuh tidak tertutup jendela demonstrasi.
- Semua bantuan dapat diakses dengan kontrol yang nyaman di layar kecil.

## 10. Pengujian penerimaan

### Fungsional
- Pemain dapat menyelesaikan lima misi dan tantangan lima nila.
- Misi dapat dilewati/diulang sesuai desain dan progres tersimpan.
- Pemain dapat lanjut setelah keluar dari tutorial.
- Pemain boleh melanjutkan ke pelajaran berikutnya meskipun nilai di bawah 80.
- Bantuan dapat dinyalakan/dimatikan dan diminta manual.

### Adaptasi
- Satu kesalahan tidak langsung mengubah tingkat bantuan.
- Kesalahan berulang memunculkan petunjuk yang relevan.
- Keberhasilan konsisten mengurangi bantuan.
- Adaptasi pada satu kemampuan tidak mengubah kemampuan lain.
- Dialog tidak berulang terus-menerus.

### Integritas gameplay
- Tidak ada perubahan nilai tuning FishingSim.
- Tidak ada perubahan peluang bite, profil ikan, berat, stamina, drag, kekuatan senar, line wear, atau landing akibat bantuan tutorial.
- Sentakan divalidasi oleh state gameplay yang sama.
- Demo tidak menghasilkan state permainan kedua.

### UI dan performa
- Kambangan, senar, ikan, indikator tegangan, dan kontrol tetap terlihat.
- Dialog dan jendela demo tidak menghalangi input sentuh.
- Tidak ada pause atau penurunan simulasi akibat dialog.
- Uji desktop dan HP landscape.
- Uji performa perangkat nyata dicatat terpisah; headless tidak boleh diklaim sebagai uji perangkat fisik.

## 11. Hal yang belum dikunci

Hal-hal berikut tidak boleh ditebak saat implementasi:
- Nama, tampilan akhir, suara, dan animasi karakter pemandu.
- Kalimat dialog final dan voice-over.
- Nilai ambang adaptasi final; perlu playtest.
- Target akurasi lemparan dan definisi jarak ideal pada kolam.
- Detail profil nila, berat target, dan distribusi variasi ikan untuk tantangan.
- Format visual final buku catatan.
- Detail penyimpanan lintas perangkat jika akun/cloud save belum tersedia.

Gunakan placeholder yang jelas dan konfigurasi awal konservatif. Jangan memperluas lingkup menjadi Tutorial Lele/Bawal pada pekerjaan implementasi Nila.

## 12. Urutan implementasi

1. Audit scene dan sistem yang sudah ada; pastikan tidak ada tutorial serupa yang sudah dibuat.
2. Tambahkan event/telemetry read-only yang diperlukan dari FishingSim.
3. Implementasikan TutorialManager dan progres misi.
4. Implementasikan GuideController adaptif per kemampuan.
5. Implementasikan dialog yang aman untuk gameplay dan layar kecil.
6. Implementasikan demonstrasi langsung dan jendela animasi ringan.
7. Implementasikan lima misi dan tantangan lima nila.
8. Implementasikan evaluasi dan buku catatan.
9. Tambahkan penyimpanan progres versioned.
10. Tambahkan tes deterministik dan CI; lakukan regresi pada seed yang sama.
11. Uji desktop, Web, serta HP fisik sebelum menyatakan siap rilis.

Setiap tahap harus diuji sebelum lanjut. Jika regresi muncul, perbaiki dahulu. Jangan mengubah main, melakukan merge, atau deployment tanpa persetujuan pengguna.

## 13. Kriteria selesai

Tutorial Nila dapat dinyatakan siap setelah:
- Lima misi dan tantangan akhir dapat dimainkan.
- Pemandu adaptif berfungsi per kemampuan.
- Demonstrasi kombinasi berfungsi dan tidak mengganggu permainan.
- Evaluasi dan buku catatan konsisten.
- Progres dapat disimpan dan dilanjutkan.
- Tidak ada perubahan gameplay inti yang tidak disetujui.
- Tes otomatis lulus dan hasil perangkat nyata didokumentasikan.
- Dokumentasi implementasi mencerminkan kode yang benar-benar dibuat.

**Status akhir dokumen:** spesifikasi desain disetujui; fondasi Batch 01–02 tersedia, misi dan tantangan lengkap belum diimplementasikan.

## Revisi keputusan pengguna setelah review 03A
Untuk putaran panduan pertama saja, pengguna menyetujui freeze pembelajaran
pada tindakan penting dan retry per tahap, bukan latihan bebas setelah lempar.
Ketentuan lama tanpa freeze tetap berlaku untuk latihan terbimbing, tantangan
dan permainan normal. Lihat [implementasi aktual](TUTORIAL_NILA_GUIDED_LOOP.md)
untuk ambang awal, checkpoint, evaluasi dan batasan.

### Revisi kontinuitas setelah uji pengguna
Gabungkan sentak, fight, reel/drag, dan serok menjadi satu bagian panduan live.
Freeze boleh sebelum sentak pertama untuk menjelaskan sinyal makan, tetapi
tidak lagi pada awal fight, saat drag bekerja, atau saat serok tersedia.
Retry checkpoint tetap berlaku hanya jika gagal; statistik dan penilaian
tetap memakai enam misi tersimpan tanpa migrasi progres.
