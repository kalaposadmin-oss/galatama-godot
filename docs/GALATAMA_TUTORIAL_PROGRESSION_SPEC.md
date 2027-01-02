# GALATAMA — Spesifikasi Tutorial Bertingkat

> Update Batch 01–02: menu sekolah, penyimpanan progres, katalog kurikulum dan latihan dasar Nila sudah tersedia. Misi berpemandu, tantangan akhir, evaluasi dan tutorial Lele/Bawal masih rencana. Lihat [status implementasi aktual](TUTORIAL_FOUNDATION_BATCH_01_02.md).

**Versi dokumen:** 1.0  
**Status:** Rancangan disetujui untuk pengembangan; belum diimplementasikan  
**Tanggal:** 1 Januari 2027  
**Cakupan:** Tutorial pemandu untuk nila, lele, dan bawal air tawar

Dokumen ini mencatat progres pembelajaran memancing yang disepakati. Source game saat ini masih berisi satu kolam latihan, satu set perlengkapan otomatis, dan nila. Isi dokumen ini adalah rencana pengembangan; tidak menyatakan fitur-fitur berikut sudah tersedia.

## 1. Tujuan tutorial

Pemain belajar memancing dengan mengamati kambangan, membuat satu keputusan pada satu waktu, lalu merasakan akibatnya saat ikan menyambar dan melawan. Pemandu lapak memberikan arahan singkat di dalam suasana kolam.

Tutorial memakai satu loop dasar yang sama:

1. Siapkan setelan.
2. Arahkan dan lempar umpan.
3. Amati kambangan.
4. Sentak saat tanda makan cukup jelas.
5. Kendalikan tarikan dan tegangan senar.
6. Serok ikan dan lihat hasil timbang.

Setiap tahap memperkenalkan paling banyak satu keputusan persiapan baru. Pemain dapat membuka ulang panduan dan mencoba ulang latihan. Nilai evaluasi menjadi masukan; nilai rendah tidak mengunci progres dan tidak memaksa pemain mengulang.

## 2. Menu dan peran pemandu

Menu **Belajar Memancing** membuka tiga pelajaran:

| Pelajaran | Fokus | Status awal yang direncanakan |
|---|---|---|
| 1. Nila | Loop dasar, membaca kambangan, sentak dan fight | Terbuka pertama |
| 2. Lele | Menyetel kedalaman umpan dekat dasar | Terbuka setelah pelajaran Nila selesai |
| 3. Bawal air tawar | Memilih set perlengkapan lengkap sesuai target kolam | Terbuka setelah pelajaran Lele selesai |

Pelajaran yang sudah terbuka bisa diulang dari menu. Akses berikutnya bergantung pada penyelesaian latihan sebelumnya, bukan ambang nilai tertentu.

Pemandu muncul di lapak atau sebagai panel kecil yang tidak menutup kambangan, senar, atau ikan. Ia menyampaikan satu arahan singkat, menunggu tindakan pemain, lalu memberi tanggapan sesuai hasil. Dialog dapat dilewati atau dibaca ulang. Nama dan tampilan pemandu belum dikunci.

## 3. Pelajaran Nila — alat siap, belajar membaca air

### Persiapan

Satu set pinjaman sudah terpasang otomatis: joran, senar, reel, kambangan, pemberat, kail, dan umpan. Kedalaman awal juga otomatis, supaya pemain bisa langsung mulai.

Pemandu menjelaskan fungsi kambangan dan menunjukkan bahwa pemberat perlu diseimbangkan agar kambangan tegak serta tanda halus tetap terlihat. Pemain tidak perlu memilih komponen alat pada pelajaran ini.

### Urutan latihan

1. Pemandu membantu pemain membidik spot dan mengatur tenaga lempar.
2. Pemain melempar satu kali dan mengamati kambangan.
3. Kambangan memberi satu gerakan kecil yang belum cukup menjadi tanda sentak.
4. Pemain menunggu gerakan yang lebih mantap, lalu menyentak.
5. Saat nila melawan, pemain belajar menggulung ketika aman dan memberi senar ketika drag membayar senar.
6. Pemandu membantu pemain menyerok ikan.
7. Hasil memperlihatkan spesies, berat, rekor, dan satu saran yang berhubungan dengan keputusan pemain.

### Tantangan setelah latihan

Misi demo yang disepakati adalah mendaratkan **lima ikan nila**, kemudian menampilkan evaluasi. Evaluasi mengulas waktu membaca kambangan, waktu sentak, kendali tarikan, dan pendaratan. Pemain bebas lanjut atau mencoba kembali tanpa syarat nilai minimum.

## 4. Pelajaran Lele — kedalaman umpan

Set perlengkapan tetap dipilih otomatis. Kedalaman menjadi pengaturan baru yang dipilih pemain melalui stopper atau pilihan visual sederhana: **tengah air**, **dekat dasar**, dan **dasar**.

### Cara mengajarkan

1. Pemandu menunjukkan kedalaman dasar kolam secara visual.
2. Pemain mengatur stopper agar umpan berada dekat dasar.
3. Jika umpan menyentuh lumpur atau tersangkut, pemandu menjelaskan cara menaikkan setelan sedikit.
4. Pemain melempar dan membaca sambaran lele.
5. Pemain memakai kontrol fight yang sudah dipelajari pada nila.

Setelan awal diarahkan dekat dasar, sedikit terangkat dari lumpur. “Dekat dasar” tidak berarti kail wajib menyentuh lantai kolam. Kedalaman dapat berubah sesuai dasar, umpan, dan kebiasaan ikan di kolam.

Target hitungan tangkapan khusus pelajaran Lele belum dikunci. Rekomendasi awal adalah meminta pemain berhasil memilih kedalaman yang layak dan mendaratkan satu lele selama latihan.

## 5. Pelajaran Bawal — merakit perlengkapan lengkap

Pelajaran Bawal membuka pemilihan joran, senar, kambangan, pemberat, kail, dan umpan. Pemandu menjelaskan satu komponen per langkah. Pemain mendapat set rekomendasi yang bisa dipakai langsung atau diubah.

### Informasi pemilihan

Kartu kolam menjelaskan spesies bawal yang digunakan dan perkiraan ukuran tangkapan di kolam tersebut. Rekomendasi alat mengikuti ukuran target dan aturan kolam, bukan nama spesies saja.

Pemain melihat kecocokan alat melalui alasan praktis:

- Joran membantu meredam beban dan mengarahkan ikan.
- Senar mempunyai batas daya tarik; berat ikan tidak sama dengan nilai beban senar yang dibutuhkan.
- Pemberat diseimbangkan dengan kambangan dan umpan.
- Kail dipilih dari bukaan serta ketebalan kawat yang cocok dengan umpan dan target.
- Alat yang terlalu ringan meningkatkan risiko saat ikan memberi tarikan kuat.
- Kambangan yang tidak seimbang membuat tanda makan sulit dibaca.

Kecocokan ditampilkan sebagai **Cocok**, **Masih bisa dipakai**, atau **Berisiko**, disertai alasan. Kombinasi di luar rekomendasi tetap boleh dicoba; risiko dan akibatnya terlihat pada tekukan joran, tegangan, drag, dan kemungkinan kail lepas atau senar putus.

Tutorial awal Bawal tetap menggunakan rangkaian pelampung agar bahasa kontrol kambangan berlanjut. Teknik dasar/glosor dapat ditambahkan sebagai materi lanjutan setelah loop ini nyaman dimainkan.

## 6. Rujukan perlengkapan awal

Angka berikut adalah bahan kalibrasi game. Panduan pemancing dan karakter kolam memberi rentang berbeda; angka final perlu dicocokkan dengan ukuran ikan yang dirancang dan aturan kolam rujukan.

| Target latihan | Rujukan awal | Penerapan di game |
|---|---|---|
| Nila | Sejumlah panduan kolam memberi kisaran senar monofilamen sekitar 0,16–0,22 mm. | Senar kelas ringan, joran ringan/sedang, kail kecil berkawat halus, kambangan sensitif yang diseimbangkan pemberat. |
| Lele | Panduan galatama memberi kisaran mono sekitar 0,28–0,35 mm untuk target kolam; setelan umpan biasanya dekat dasar. | Senar kelas sedang/kuat, kail lebih kokoh, kedalaman dekat dasar dan dapat dinaikkan bila tertutup lumpur. |
| Bawal kolam sedang/besar | Rujukan galatama bawal menyebut mono sekitar 0,26–0,30 mm dan joran kelas sedang/kuat. Beberapa rig memakai pelampung; sejumlah contoh lapangan memakai glosor. | Rekomendasi mengikuti kelas ukuran kolam. Tutorial awal menggunakan rig pelampung; kelas lanjutan dapat membuka glosor. |

Keseimbangan pemberat diuji dengan kambangan di air tenang: antena tetap terlihat dan gerak kecil masih terbaca. Satu panduan setelan menyarankan hanya sebagian kecil antena berada di atas air; angka segmen final disesuaikan dengan model kambangan game.

Nomor kail bervariasi antar seri dan merek. UI tutorial memakai kategori visual **kecil**, **sedang**, dan **besar**, ditambah ketebalan kawat. Angka nomor tertentu baru dipakai setelah seri/standar kail untuk game dipilih.

## 7. Dialog kontekstual

Contoh dialog yang memberi instruksi dan menunggu tindakan:

- **Nila, sebelum lempar:** “Set pinjaman sudah siap. Arahkan lemparan ke spot yang kamu mau.”
- **Nila, gerakan kecil:** “Kambangan baru tersendal. Amati sebentar sebelum menyentak.”
- **Nila, tarikan mantap:** “Sekarang tandanya menetap. Sentak satu kali.”
- **Lele, set kedalaman:** “Geser stopper sampai umpan mendekati dasar. Sisakan sedikit jarak dari lumpur.”
- **Bawal, pilihan set:** “Kolam ini berisi bawal yang bisa memberi tarikan kuat. Coba set rekomendasi, atau rakit sendiri.”
- **Bawal, senar terbebani:** “Tarikannya naik. Hentikan gulungan dan biarkan drag melepas senar.”
- **Hasil lepas:** “Senar menanggung beban terlalu lama. Coba tingkatkan daya tahan senar atau kurangi gulungan saat ikan lari.”

Dialog tidak menggantikan gerak kambangan atau alat sebagai tanda utama. Jika bantuan dimatikan, pemain tetap memperoleh umpan balik lewat visual dan audio game.

## 8. Evaluasi pemain

Evaluasi singkat melihat tindakan yang baru diajarkan:

| Pelajaran | Bagian yang dinilai |
|---|---|
| Nila | Membaca tanda, waktu sentak, kendali tarikan, dan pendaratan |
| Lele | Pilihan kedalaman, pembacaan kambangan, kendali tarikan, dan pendaratan |
| Bawal | Kecocokan set alat, pembacaan sambaran, kendali tegangan, dan pendaratan |

Tampilkan hasil yang dapat ditindaklanjuti, bukan hanya angka. Contoh: “Kedalaman sudah dekat dasar; sentakan dilakukan saat umpan baru diuji.” Pemain boleh mengulang pelajaran tanpa kehilangan alat atau progres.

## 9. Batas fitur

### Sudah ada pada prototipe menurut dokumentasi v0.0.13

- Main menu yang membuka latihan.
- Satu kolam latihan, satu set perlengkapan otomatis, dan satu spesies nila.
- Loop lempar, kambangan, sentak, fight, serok, hasil, dan coba lagi.

### Masih rencana

- Menu dengan tiga pelajaran ikan.
- Pemandu dan dialog kontekstual.
- Misi lima nila beserta evaluasi tutorial.
- Pengaturan stopper/kedalaman untuk lele.
- Pemilihan set lengkap untuk bawal.
- Data terpisah per ukuran target dan aturan kolam.
- Angka final diameter senar, daya tahan, nomor/ukuran kail, pemberat, dan karakteristik kambangan.

Tidak ada perubahan gameplay atau visual yang dibuat melalui dokumen ini.

## 10. Rujukan

- [Xi Fishing — Cara Memilih Ukuran Senar Pancing](https://xifishing.id/tips-mancing/cara-memilih-ukuran-senar-pancing/) — rentang awal senar air tawar dan catatan bahwa nomor/diameter/kekuatan bisa berbeda antarproduk.
- [Xi Fishing — Cara Pasang Pelampung Pancing yang Benar dan Sensitif](https://xifishing.id/tips-mancing/cara-pasang-pelampung-pancing-sensitif/) — keseimbangan pemberat dan kambangan.
- [KOMBI.ID — Tips Sukses Mancing Galatama Bawal](https://kombi.id/read/2024/04/02/tips-sukses-mancing-galatama-bawal/) — contoh joran, senar, dan variasi umpan galatama bawal.
- [Kementerian Kelautan dan Perikanan — Identifikasi Mata Pancing](https://ppid.kkp.go.id/upt/balai-besar-penangkapan-ikan/news/detail/identifikasi-mata-pancing/) — ukuran mata pancing didasarkan pada bukaan dan diameter kawat serta catatan pekerjaan standardisasi penomoran.
- [Cara Mancing Lele Galatama](https://wisatamancing.com/index.php/2025/06/15/cara-mancing-ikan-lele-galatama-agar-juara/) — contoh setelan lele kolam; digunakan sebagai rujukan lapangan, bukan standar wajib.
