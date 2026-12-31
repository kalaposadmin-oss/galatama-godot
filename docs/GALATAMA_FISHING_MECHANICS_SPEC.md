# GALATAMA — Spesifikasi Sistem Memancing

**Versi** 0.4-draft  
**Status** rancangan untuk ditinjau, belum diimplementasikan  
**Mesin** Godot 4.x, sasaran awal Android landscape  
**Ruang lingkup** satu lapak, satu kolam, satu joran, kambangan, satu umpan, ikan nila

Dokumen ini menggantikan mekanik inti pada versi 0.2-draft dan menambahkan catatan teknik dari panduan badan perikanan. Fokusnya pengalaman memancing dengan kambangan sebagai tanda utama, lemparan yang punya lintasan, senar yang bereaksi pada beban, serta kesinambungan visual ikan saat dikaitkan dan diangkat. Perilaku kambangan dapat berbeda menurut jenis umpan, jenis ikan, dan susunan pancing.

GDD utama masih memuat aturan kontrol dan pendaratan versi sebelumnya. Sebelum coding, bagian mekanik yang bertentangan perlu diselaraskan. Ekonomi, mode lomba, poin, dan progresi umum tetap mengikuti GDD utama.

## 1. Arah pengalaman

Pemain duduk di lapak dan melihat permukaan kolam dari sudut pandang pemancing. Ia mengarahkan lemparan, mengamati kambangan, menafsirkan tarikan, mengatur joran dan reel, lalu menyerok ikan.

Pusat perhatian pemain adalah kambangan. Jendela pembesar kecil membantu melihat gerak halusnya sambil mempertahankan pandangan terhadap joran, senar, dan air. Isyarat visual terasa alami. Bantuan seperti getaran dan teks dapat diatur aksesibilitasnya.

Prinsip desain

- Pemain baru segera dapat mencoba melempar dan mengamati kambangan.
- Pemain berpengalaman memperoleh keunggulan melalui observasi dan kendali yang baik.
- Ikan dan alat memberi petunjuk yang konsisten. Pemain dapat memahami alasan berhasil atau gagal.
- Setiap input punya akibat fisik yang dapat dilihat.
- Berat ikan tidak dipastikan dari satu gerakan kambangan. Perkiraan beban datang setelah kail terkait.
- Satu joran, satu kambangan, dan satu jenis nila cukup untuk menguji inti permainan.
- Tingkat kesulitan bertambah melalui pengurangan bantuan dan variasi perilaku, bukan melalui hasil yang dimanipulasi.

## 2. Ruang lingkup prototipe

### Masuk prototipe

- Satu kolam latihan dengan air, tepian, satu lapak, dan batas area lempar.
- Kamera orang pertama dari lapak.
- Satu model joran, reel, senar, kambangan, kail, umpan, serok, dan ikan nila.
- Lemparan berbasis arah dan ayunan joran.
- Perilaku ikan dengan fase mendekat, menguji umpan, membawa umpan, melawan, lelah, dan menyerok.
- Umpan dapat tidak dimakan. Sentakan kecil belum tentu sambaran.
- Pertarungan memakai tegangan senar dan interaksi reel.
- Satu hasil tangkapan atau kegagalan yang bisa langsung dicoba ulang.
- Bantuan pemula untuk bidikan, drag, dan membaca tanda.

### Ditunda

Toko, banyak kolam, racikan umpan, lomba, lawan komputer, multiplayer, katalog ikan, ekonomi lengkap, dan perlengkapan tingkat tinggi.

## 3. Kamera dan tanda di layar

### Pemandangan utama

Kamera memperlihatkan bagian lapak, joran, jalur senar yang terlihat, serta area air tempat kambangan jatuh. Bidikan awal cukup stabil. Guncangan kamera hanya muncul ringan ketika joran menerima beban.

### Jendela dekat kambangan

Jendela pembesar menampilkan kambangan dan area air sekitarnya dalam skala lebih dekat. Jendela ini bukan kamera fisik lain di dalam kolam, melainkan pembesaran tampilan agar gerak kecil mudah dibaca.

Ketentuan tampilan

- Kambangan tetap terlihat di pemandangan utama saat jendela pembesar aktif.
- Jendela tidak menutupi joran atau bagian penting senar.
- Ketika ada gerakan, pembesaran boleh meningkat sebentar dengan animasi halus.
- Gerak kambangan dijelaskan lewat bentuk dan arah gerak, bukan ikon yang terus berkedip.
- Teks kecil dapat menunjukkan keadaan seperti “tunggu”, “umpan dibawa”, atau “senar tegang” jika bantuan diaktifkan.
- Warna bukan satu-satunya cara untuk menyampaikan bahaya. Bentuk, gerakan, suara, dan teks ikut memberi petunjuk.

## 4. Kontrol sentuh

Kontrol mengubah gerak jari menjadi arah atau tenaga yang berkelanjutan. Menekan layar tanpa keputusan arah atau durasi tidak seharusnya menjadi strategi utama.

| Tahap | Kontrol utama | Hasil kendali |
|---|---|---|
| Membidik lewat joystick | Geser jempol kiri | Mengatur arah joran dan sasaran lempar secara analog |
| Membidik langsung | Ketuk titik air lalu geser retikel | Memilih sasaran di layar dan mengoreksinya sebelum melempar |
| Melempar | Tarik jempol kanan ke belakang, ayunkan ke depan, lalu lepas | Menentukan tenaga dan lintasan umpan |
| Menunggu | Geser kiri untuk mengatur arah joran, amati kambangan | Mengelola posisi joran dan kelonggaran senar |
| Menyentak | Gerakkan jempol kanan ke atas dengan satu gestur | Memberi sentakan joran pada waktu pilihan pemain |
| Melawan | Arahkan joran dengan kiri, putar reel secara melingkar dengan kanan | Mengendalikan tekanan dan mengambil senar |
| Menyerok | Hentikan reel, arahkan serok ke ikan, lalu angkat | Menempatkan ikan ke dalam serok |

Sediakan mode sederhana untuk pemain baru. Mode ini memperlebar jendela sentakan, membantu drag, dan mengarahkan serok setelah ikan berada di posisi yang benar. Mode bantuan tidak mengubah hasil ikan secara tersembunyi.

Dua jempol harus dapat dipakai bersamaan. Ketika pointer dibatalkan, jendela kehilangan fokus, atau permainan dijeda, semua input dihentikan agar reel dan joran tidak tertahan tanpa sengaja.

### Membidik langsung di layar HP

Ketuk bagian air untuk menempatkan retikel sasaran. Geser retikel untuk mengoreksi titik jatuh, lalu lepaskan sentuhan untuk mengunci sasaran. Setelah sasaran terkunci, lakukan gestur tarik-ke-belakang lalu ayun-ke-depan untuk menentukan tenaga lempar. Joystick kiri tetap tersedia untuk pemain yang lebih nyaman mengarahkan joran secara analog.

Sentuhan pada panel pembesar kambangan dan elemen HUD ditangani UI, bukan dianggap sasaran air. Titik sasaran dihitung dengan raycast dari kamera ke permukaan kolam dan dibatasi area lapak. Game menampilkan bayangan titik jatuh perkiraan saat bantuan bidik aktif. Lemparan tetap memakai lintasan fisik dan dapat meleset sesuai arah serta tenaga gestur.

Kedua cara bidik mengubah nilai sasaran 3D yang sama. Pemain dapat memilih joystick atau sentuh langsung tanpa mengubah fisika lemparan.

## 5. Sistem lemparan

Lemparan terdiri dari persiapan, ayunan, lepas, lintasan, dan jatuh ke air.

1. Pemain mengarahkan joran.
2. Tarikan ke belakang menyiapkan tenaga.
3. Ayunan ke depan membengkokkan joran sesaat.
4. Saat jari dilepas, umpan dan kambangan meluncur.
5. Gravitasi menentukan lengkungan lintasan.
6. Kambangan menyentuh air, membuat percikan, lalu mengapung dan bergoyang sampai stabil.
7. Senar keluar dari reel sesuai jarak dan sudut lempar.

Gerak joran, umpan, kambangan, dan senar berjalan berurutan serta saling terhubung. Kambangan tidak berpindah langsung ke titik tujuan.

Lemparan berpengaruh pada permainan

- Arah gestur menentukan arah jatuh.
- Kecepatan ayunan dan waktu melepas menentukan jarak.
- Lemparan yang terlalu kuat menimbulkan percikan lebih besar.
- Lemparan yang mendarat dekat ikan dapat membuatnya menjauh.
- Pemain dapat salah membidik. Umpan jatuh ke titik yang benar-benar dipilih lintasannya.
- Bantuan pemula boleh memberi perkiraan titik jatuh, kemudian dikurangi secara bertahap.

### Gerak joran saat melempar

Joran sedikit melengkung saat menerima percepatan. Setelah umpan terlepas, joran kembali lurus dengan ayunan ringan. Respons ini memberi rasa tenaga pada lemparan sebelum ada ikan yang menggigit.

## 6. Model senar dan kambangan

### Susunan pancing

Sistem memperlakukan dua bagian senar dengan perilaku berbeda

1. Bagian joran ke kambangan berada di udara dan melengkung karena beratnya sendiri, angin, dan gerakan joran.
2. Bagian kambangan ke kail berada di dalam air dan dipengaruhi arus, kedalaman, umpan, serta gerakan ikan.

Senar tetap tersambung ke reel, kambangan, dan kail. Saat ikan terkait, kail tetap tersambung pada mulut ikan.

### Kendur dan tegang

Game menghitung panjang senar yang tersedia dan jarak antartitik sambung.

- Jika masih ada kelonggaran, senar membentuk lengkungan yang bergerak perlahan.
- Jika kambangan atau ikan menarik senar, lengkungan berkurang bertahap.
- Saat kelonggaran habis, senar menegang.
- Ketika ikan berubah arah, arah senar dan lengkungannya mengikuti gaya baru.
- Gerakan ikan kecil membuat getaran yang melemah saat merambat ke arah joran.
- Tegangan berlebihan dapat membuat drag melepas senar atau senar putus sesuai batas alat.

Senar tidak selalu lurus bahkan saat tegang. Pada tegangan tinggi, jalurnya tampak hampir lurus dengan getaran halus. Pada kondisi kendur, bentuk lengkungan lebih kentara.

### Cara kerja kambangan

Kambangan mengapung karena daya apung. Ia mengikuti permukaan air, angin, arus ringan, tarikan senar, dan beban umpan.

Permukaan air memiliki gerakan kecil yang konsisten. Pengaruh air tidak boleh membuat tanda sambaran palsu yang terasa tidak adil. Saat ikan menyentuh atau membawa umpan, gerakan yang timbul berasal dari perubahan gaya senar dan posisi ikan.

Gunakan kambangan kecil yang seimbang dengan beban rig supaya ikan dapat menariknya dengan sedikit hambatan. Gerak yang mungkin terlihat meliputi sentakan kecil, pergeseran mendatar, rebah ke samping, naik ketika ikan membawa umpan ke atas, atau tenggelam. Kambangan tidak harus selalu tenggelam penuh.

## 7. Perilaku ikan dan tanda kambangan

Setiap nila mempunyai posisi, arah renang, kecepatan, stamina, kewaspadaan, minat pada umpan, dan kekuatan. Satu jenis nila dapat memiliki beberapa profil perilaku. Profil mengubah cara ikan mendekati umpan, menguji, serta melawan.

### Keadaan ikan

| Keadaan | Perilaku ikan | Respons kambangan |
|---|---|---|
| Berenang | Menjelajahi area kolam | Tidak ada tanda gigitan; bayangan atau riak hanya petunjuk lingkungan |
| Mendekat | Menilai umpan dan situasi | Air dapat beriak kecil, kambangan umumnya belum tertarik |
| Menguji | Menyentuh atau mencicipi umpan | Satu atau beberapa sentakan pendek, lalu kambangan kembali |
| Membawa umpan | Bergerak menjauh atau menyamping dengan umpan | Kambangan turun atau bergeser secara berkelanjutan |
| Terkait | Kail mengait setelah sentakan pemain | Senar tegang, joran melengkung, ikan melawan |
| Mendekat ke serok | Stamina berkurang | Ikan melambat, tetapi masih dapat melakukan semburan terakhir |
| Didaratkan | Ikan masuk serok dan serok diangkat | Senar dan ikan tetap tersambung sampai transisi timbang selesai |

Perpindahan keadaan ditentukan oleh jarak, respons ikan, karakter ikan, gangguan, kondisi umpan, serta tindakan pemain. Ikan dapat menolak umpan dan menjauh.

### Tanda untuk dibaca pemain

- Sentakan pendek yang segera pulih menandakan ikan sedang menguji umpan atau gangguan kecil.
- Tarikan yang menetap dan menurunkan atau menggeser kambangan menandakan umpan dibawa.
- Senar mulai tegang dan joran ikut menunduk saat gaya tarikan bertambah.
- Arah gerak kambangan membantu pemain membaca arah tarikan.
- Suara air dan getaran bersifat tambahan. Gerak kambangan dan senar tetap cukup untuk dipahami tanpa audio.

### Pola makan dan lari untuk variasi

Gunakan empat pola nila sebagai variasi individu dalam satu spesies. Pola ini merupakan rancangan permainan yang terinspirasi dari variasi tanda kambangan, bukan klaim bahwa nila nyata selalu mengikuti empat tipe tetap.

| Profil permainan | Tanda awal | Perlawanan setelah terkait |
|---|---|---|
| Pencicip | Beberapa sentakan singkat sebelum tarikan mantap | Lari pendek, lalu jeda |
| Penarik pelan | Kambangan miring atau turun perlahan | Menjaga tekanan cukup lama, mudah dikendalikan dengan drag sesuai |
| Pelari samping | Kambangan bergeser mendatar | Menarik melintasi lapak dan mengubah arah |
| Penyembur kuat | Tarikan mantap lalu gerak cepat | Semburan lebih kuat dan lebih sering membayar senar melalui drag |

Kondisi spot dan air memberi variasi tambahan. Bayangan, tepian, tanaman air, atau bagian teduh menjadi titik yang dapat dipilih. Angin atau arus ringan menggeser kambangan dan senar. Perubahan kondisi harus terbaca dari lingkungan dan tetap sama untuk satu lemparan, supaya hasil tidak terasa acak.

## 8. Sentakan dan kualitas kaitan

Sentakan tidak dinilai dari satu batas waktu rahasia saja. Game membaca kapan tarikan menetap, keadaan senar, arah joran, serta gerakan pemain.

Aturan awal untuk dicoba

- Sentakan saat fase menguji umpan biasanya tidak mengaitkan ikan.
- Tarikan yang bertahan melewati ambang awal mulai membuka kesempatan mengaitkan.
- Petunjuk SENTAK aktif pada pembaruan yang sama ketika simulasi mengonfirmasi tarikan menetap. Input sentak juga diterima sejak saat itu. Tampilan petunjuk dan syarat input memakai pemicu yang sama.
- Target jendela respons awal sampai sekitar lima detik dapat dipakai sebagai batas kemurahan hati permainan. Lima detik bukan aturan universal memancing nyata.
- Sentakan yang terlalu dini dapat membuat umpan terlepas.
- Sentakan yang terlambat dapat berakhir dengan ikan melepas umpan.
- Arah joran dan kelonggaran senar memengaruhi mutu kaitan.
- Kaitan lemah tetap mungkin mendarat, tetapi kail lebih mudah terlepas.
- Mengulang sentakan terus-menerus tidak meningkatkan peluang. Setelah satu gestur, joran memerlukan waktu kembali sebelum sentakan berikutnya.

Tanda gigitan dan waktu sentak perlu divariasikan. Tanda singkat dapat menjadi sentuhan umpan, sedangkan gerak kambangan yang menetap menunjukkan umpan sedang dibawa. Aturan lima detik hanya nilai awal untuk uji kenyamanan dan tidak boleh menimbulkan jeda setelah tanda jelas.

## 9. Pertarungan, drag, dan rasa berat

Setelah kail mengait, ikan, kail, senar, joran, dan reel memakai satu simulasi yang sama. Animasi hanya menggambarkan hasil simulasi.

### Gerak ikan

Ikan memilih lari menyamping, menyelam, mendekat, berputar, menggeleng, beristirahat, atau menyembur lagi. Gerakannya memiliki percepatan terbatas dan dipengaruhi stamina, ruang, profil perilaku, serta gaya senar.

Sebelum gerakan kuat, tubuh atau arah ikan memberi petunjuk singkat. Variasi tetap ada, tetapi pemilik ikan mendapat waktu untuk bereaksi.

### Kendali pemain

- Setelah tanda gigitan yang meyakinkan, pemain mengambil kelonggaran senar lalu memberi sapuan joran singkat ke atas atau ke samping untuk mengaitkan ikan.
- Joran diarahkan untuk mengubah sudut tekanan dan dijaga tetap melengkung selama pertarungan.
- Saat ikan menarik senar keluar melalui drag, pemain berhenti menggulung dan membiarkan drag bekerja.
- Setelah lari ikan mereda, pemain mengangkat joran untuk memberi tekanan, lalu menggulung saat menurunkan joran secara terkendali.
- Jika ikan bergerak ke arah pemain dan senar mulai kendur, pemain menggulung untuk mengambil kelonggaran.
- Drag disetel sebelum bertarung agar dapat melepas senar sebelum batas putus tercapai. Pemain pemula mendapat setelan otomatis. Pemain mahir dapat memilih setelan sendiri.
- Mengencangkan drag berlebihan atau menggulung saat drag sedang melepas senar meningkatkan beban.
- Senar kendur terlalu lama mengurangi kendali dan meningkatkan risiko kail terlepas.
- Senar putus terjadi setelah beban melewati batas selama durasi tertentu.
- Pemain dapat melepas reel untuk mengurangi beban.

Berat dan kekuatan diperlakukan sebagai dua nilai yang berhubungan namun berbeda. Berat memengaruhi inersia ikan. Daya sembur, durasi lari, stamina, dan kecenderungan mengubah arah menentukan pola perlawanan. Ikan dengan berat sedang dapat memberi perlawanan kuat. Ukuran tepat dalam kilogram baru diperlihatkan setelah ikan ditimbang.

### Cara menyampaikan berat tarikan

- Joran membengkok mengikuti besar dan arah gaya.
- Senar menegang dan bergetar, lalu sedikit mengendur ketika ikan berhenti menarik.
- Reel melambat atau melepas senar saat drag bekerja.
- Animasi tangan, bunyi reel, dan getaran pendek menambah umpan balik.
- Indikator tegangan kecil menjadi bantuan tambahan. Gerak alat tetap menunjukkan beban tanpa harus terus melihat meter.
- Sebelum timbang, gunakan kesan beban seperti ringan, sedang, atau berat berdasarkan tegangan, frekuensi drag, dan gerak ikan. Jangan tampilkan angka kilogram sebagai prediksi pasti.

Tidak ada kemajuan tangkapan otomatis yang terus terisi. Ikan mendekat karena kombinasi arah joran, pengaturan drag, pengambilan senar, perilaku, dan stamina.

## 10. Menyerok dan kesinambungan ikan

Pendaratan harus tampak sebagai satu kejadian yang berlanjut dari pertarungan.

1. Ikan dibawa mendekati permukaan.
2. Pemain mengarahkan serok ke bawah jalur ikan.
3. Pemain mengarahkan kepala ikan ke bukaan serok.
4. Ikan masuk ke volume serok dan pemain mengangkatnya.
5. Ikan yang sama tetap terlihat saat berada di jaring dan dibawa ke timbang.

Ketentuan visual dan teknis

- Satu objek ikan 3D digunakan dari berenang sampai timbang.
- Identitas, ukuran, posisi, orientasi, pose, serta animasi ikan diteruskan saat ikan masuk serok.
- Kail tersambung ke mulut ikan selama fase terkait.
- Senar tersambung dari joran menuju kambangan dan kail sesuai keadaan alat.
- Saat ikan masuk jaring, transformasinya dipindahkan secara kontinu, bukan dengan mendadak menumpuk gambar baru.
- Jaring dan ikan memakai kedalaman 3D yang benar. Ikan tidak boleh tampak sebagai gambar tempel di atas jaring atau air.
- Gerak sirip dan ekor mengecil secara alami saat ikan terkekang.
- Saat diangkat keluar air, tubuh bergoyang, ekor meronta, dan percikan air mengikuti gerak angkat.
- Hasil tangkapan baru dicatat setelah ikan benar-benar tertahan dan serok terangkat.

## 11. Kegagalan dan umpan balik

Setiap kegagalan menampilkan penyebab yang dapat ditindaklanjuti.

| Hasil | Penjelasan kepada pemain |
|---|---|
| Ikan menjauh sebelum makan | Lemparan terlalu berisik atau ikan waspada |
| Umpan disentuh tetapi tak dibawa | Sentakan dilakukan saat ikan masih menguji |
| Umpan terlepas | Sentakan terlalu dini, terlambat, atau senar kendur |
| Senar putus | Beban tinggi bertahan terlalu lama atau drag kurang sesuai |
| Kail terlepas | Tegangan hilang atau kaitan awal lemah |
| Ikan lolos dari serok | Kepala atau tubuh tidak masuk bukaan serok |
| Berhasil | Tunjukkan berat, jenis ikan, dan satu hal yang dilakukan dengan baik |

Latihan tidak menghukum pemain dengan kehilangan alat. Setelah gagal, pemain dapat mencoba lagi dengan jeda singkat.

## 12. Kesulitan bertahap

| Tingkat | Mekanik yang dipelajari | Bantuan |
|---|---|---|
| Latihan | Membidik, mengayun, mengenali kambangan, dan sentakan | Perkiraan titik jatuh, tanda diperjelas, drag dibantu |
| Pemula | Membaca sentakan kecil dan tarikan menetap | Bantuan arah joran dan serok |
| Penghobi | Mengatur senar kendur, tegangan, dan waktu menggulung | Indikator tegangan ringkas |
| Terampil | Pump and reel, perubahan arah ikan, lemparan dekat area ikan | Bantuan sebagian |
| Mahir | Drag, kedalaman, umpan, dan serok mandiri | HUD minimal |
| Profesional | Persiapan set, perencanaan spot, kondisi kolam, strategi lomba | Tanpa perkiraan sasaran |

Tahap lanjut menambah keputusan secara bertahap. Fitur persiapan set dan racikan tidak masuk prototipe satu kolam.

### Cara mengurangi pengulangan

- Variasikan pola ikan nila sesuai tabel perilaku, dengan tanda awal yang dapat dipelajari.
- Sediakan tiga tipe spot yang berbeda secara visual, seperti dekat tepian, area teduh, dan tengah kolam.
- Perubahan angin atau arus ringan mengubah drift kambangan di sesi terpilih.
- Tawarkan tujuan sesi pilihan seperti lempar tepat, menunggu tarikan mantap, atau mendaratkan ikan tanpa drag terlalu lama.
- Buku catatan menyimpan berat, spot, pola sambaran, dan cara ikan melawan.
- Target sesi bersifat opsional. Pemain tetap dapat memilih mancing santai.

## 13. Model simulasi untuk pengembang

Gunakan timestep tetap untuk simulasi, terpisah dari kecepatan gambar. Titik awal 60 pembaruan per detik, lalu ukur di HP sasaran.

### Senar

Secara sederhana, jarak antartitik dibandingkan dengan panjang senar yang tersedia.

```
kelonggaran = panjang_senar_keluar - jarak_antar_titik
```

Jika kelonggaran positif, senar membentuk lengkungan. Jika panjang senar habis dan ikan menarik, tegangan meningkat. Tegangan dipengaruhi kekakuan efektif, kecepatan tarik, dan redaman. Reel mengubah panjang senar yang keluar. Drag dapat melepas senar ketika beban tinggi.

### Kambangan

Simulasikan gerak vertikal dan mendatar menggunakan daya apung, berat, arus, hambatan air, beban senar, dan gaya umpan atau ikan. Tanda sambaran berasal dari perubahan berkelanjutan pada posisi dan gaya, bukan animasi acak yang berjalan sendiri.

### Casting

Arah dan kecepatan pelepasan joran menjadi kecepatan awal umpan dan kambangan. Sasaran berasal dari joystick atau retikel sentuh. Lintasan dihitung dengan gravitasi dan batas kolam. Tumbukan dengan air memicu percikan dan gerak apung.

### Pemisahan sistem

- **Input** membaca pointer dan gestur lalu mengirim kendali.
- **Simulasi** menghitung ikan, senar, kambangan, joran, reel, kail, dan serok.
- **Visual** membaca keadaan simulasi dan menggambar hasilnya.
- **HUD** menampilkan informasi tanpa mengubah hasil.

## 14. Komponen Godot yang disarankan

```
res://
  core/
    fishing_simulation.gd
    fixed_step.gd
  fish/
    fish_behavior.gd
    fish_rig.gd
  tackle/
    rod_controller.gd
    reel_controller.gd
    fishing_line.gd
    float_controller.gd
    landing_net.gd
  input/
    touch_gestures.gd
  data/
    fish_profile.gd
    tackle_profile.gd
  scenes/
    training_pond.tscn
  ui/
    float_magnifier.tscn
    fishing_hud.tscn
  tests/
```

Simpan koefisien fisika dan parameter perilaku di Resource terpisah supaya mudah dituning. Simulasi menjadi sumber kebenaran. Renderer ikan tidak boleh menentukan apakah ikan berhasil tertangkap.

## 15. Urutan implementasi

| Lab | Cakupan | Syarat lanjut |
|---|---|---|
| Rod and Touch | Joran, gestur dua jempol, bidik langsung di air, jeda, dan pointer dibatalkan | Kedua cara bidik memilih sasaran dengan tepat; tidak ada input tersangkut |
| Casting | Ayunan, lintasan, percikan, senar keluar, dan kambangan mengapung | Daya dan arah mengubah titik jatuh secara nyata |
| Float Reading | Gerak air, sentuhan umpan, kambangan tersendal, dan tanda membawa umpan | Pemain bisa membedakan sentakan pendek dengan tarikan menetap |
| Line and Rod | Lengkungan senar, tegangan, getaran, dan lenturan joran | Kendur dan tarikan terasa berbeda secara visual |
| Fish and Bite | Nila berenang, menilai umpan, membawa, dan menolak umpan | Gerak kambangan mengikuti gaya ikan |
| Fight and Reel | Hook, drag, pump and reel, stamina, dan lepas atau putus | Menahan reel terus-menerus bukan strategi menang |
| Landing | Serok berposisi benar, ikan masuk, lalu diangkat | Ikan yang sama tetap utuh dan tersambung tanpa tumpang tindih |
| Full Loop | Integrasi lempar sampai hasil dan coba ulang | Penyebab sukses atau gagal bisa dijelaskan |

## 16. Pemeriksaan sebelum menyebut demo siap

- Arah dan jarak lempar terlihat berbeda untuk gestur berbeda.
- Percikan, joran, senar, umpan, dan kambangan mengikuti lintasan yang sama.
- Senar kendur melengkung dan berubah bentuk saat tarikan datang.
- Sentakan kecil kambangan tidak selalu dianggap sambaran.
- Tanda SENTAK muncul dan input sentak diterima pada pembaruan simulasi yang sama saat tarikan menetap terkonfirmasi.
- Tarikan menetap terlihat di kambangan, senar, dan joran secara serasi.
- Reel terasa mengubah tegangan, bukan hanya memutar animasi.
- Saat drag membayar senar, menggulung menghasilkan tekanan lebih besar daripada saat ikan berhenti.
- Ikan dengan berat berbeda menunjukkan massa yang berbeda, sedangkan variasi daya sembur dan stamina tetap terpisah.
- Arah ikan berubah secara bertahap dan tubuh mengikutinya.
- Senar tersambung pada kail dan kail pada mulut ikan setelah terkait.
- Ikan tidak berubah menjadi gambar tempel atau muncul ganda saat diangkat.
- Sentuhan, pembatalan sentuhan, dan rotasi layar tidak membuat reel terus aktif.
- Pengujian dilakukan di HP landscape nyata untuk keterbacaan kambangan dan kenyamanan ibu jari.

## 17. Keputusan yang perlu diukur saat playtest

Nilai berikut merupakan titik awal, bukan fakta biologis atau aturan semua pemancing.

- Lama sentakan kambangan yang terasa seperti umpan diuji.
- Ambang dan durasi tarikan menetap untuk menandai umpan dibawa.
- Jendela respons sentak, termasuk gagasan batas sekitar lima detik.
- Lengkungan senar yang terbaca jelas pada ukuran layar HP.
- Kekuatan joran, kecepatan reel, batas drag, dan durasi sebelum senar putus.
- Waktu fight ikan nila dan jumlah pola perilaku yang cukup terasa berbeda.
- Besar pembesaran kambangan tanpa menutup pandangan permainan.
- Mode bantuan yang paling nyaman bagi pemancing pemula.
- Apakah perbedaan pola ikan dan spot cukup terasa tanpa membuat pemain perlu membaca petunjuk panjang.

**Tahap berikut yang disarankan** adalah membangun Rod and Touch Lab, lalu Casting Lab. Keduanya membuktikan apakah gestur sentuh, ayunan joran, lintasan umpan, senar, dan kambangan terasa meyakinkan sebelum perilaku ikan atau ekonomi ditambahkan.

## 18. Rujukan teknik

Sumber berikut digunakan untuk tanda kambangan, penyetelan drag, menjaga tekanan, dan urutan meladeni ikan. Panduan tersebut menjelaskan teknik umum. Kondisi kolam, ikan, umpan, dan aturan lomba dapat mengubah pelaksanaannya.

- [South Carolina Department of Natural Resources, Fishing Guide](https://www.dnr.sc.gov/aquaticed/pdf/FishingGuide.pdf) membahas kambangan yang tersendal atau bergerak, drag, sentakan kail, menjaga joran melengkung, dan berhenti menggulung saat ikan menarik senar.
- [California Department of Fish and Wildlife, Fishing Is Simple Handbook](https://nrm.dfg.ca.gov/FileHandler.ashx?DocumentID=28748) menjelaskan bahwa kambangan dapat tersendal, bergerak di permukaan, atau rebah, lalu menyarankan mengambil senar kendur dan memberi sentakan joran.
- [Missouri Department of Conservation, Rigging Your Pole](https://mdc.mo.gov/fishing/get-started-fishing/rigging-your-pole) menganjurkan kambangan kecil dan seimbang, serta drag yang dapat melepas senar sebelum batas putus.
- [Take Me Fishing, How to Reel in Fish](https://www.takemefishing.org/how-to-fish/how-to-catch-fish/how-to-reel-in-fish/) membahas menjaga tekanan dan menggulung ketika ikan berhenti menarik.

Kesimpulan desain GALATAMA adalah membaca arah serta ketahanan tarikan, bukan menebak kilogram dari kambangan. Berat pasti ditampilkan melalui hasil timbang.

