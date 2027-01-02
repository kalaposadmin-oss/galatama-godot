# Tutorial Lele — Master UI Nila

- Lele menggunakan turunan `ui/tutorial/nila_intro.gd`: panel, Inter, warna emas, mentor Kak Bima, kamera model dan skala/hit-testing yang sama. Nila tidak diubah.
- Lima layar: kenalan, karakter ikan (mesh Lele), rangkaian (model 3D yang ada), demonstrasi tiga keadaan, praktik tiga titik.
- Diagram penampang 2D dinamis adalah alat pengajaran, bukan pengganti scene memancing. State pengukuran berasal dari `systems/fishing/pond_depth.gd`: pemberat ukur berat, pendek menenggelamkan, panjang membuat kendur, tepat tegak.
- Saat setelan berubah, pemain harus mengukur ulang. Lulus tiap titik hanya jika state tegak. Hasil akhir dikirim ke scene praktik yang sudah tersedia melalui meta `lele_rig_length`.
- Mouse, sentuhan langsung (termasuk geser), dan keyboard: panah, Enter, Space. Tidak mengaktifkan emulasi mouse global.
- `tests/check_lele_depth_ui.gd`: 75 pemeriksaan lokal headless Godot 4.8 dengan empat ukuran viewport pada salinan uji lokal, termasuk model, input sintetis, batas navigasi dan tiga titik. CI menjalankan tes check_*.gd pada repo aktual.
- Belum termasuk evaluasi visual akhir yang setara Nila, penyesuaian kedalaman saat memancing, dan pengujian fisik pada HP.
- Jangan mengubah gameplay Nila atau deploy production.

## Kedalaman dan kelonggaran senar — gameplay

- Diagram mengikuti setelan stopper bahkan sebelum UKUR. Kurva senar didasarkan pada kelebihan panjang; sudut kambangan bertambah ketika kelebihan panjang meningkat. UKUR menjalankan animasi 0,72 detik dan baru mengizinkan lanjut saat selesai dan posisi tegak.
- Saat memancing Lele, tombol stopper +/− (atau [ / ]) mengubah 0,10 m sebelum lempar; setelan dibekukan selama lempar dan pertarungan. Kedalaman dasar berasal dari posisi jatuh aktual.
- Umpan yang terlalu dangkal memperpanjang waktu pencarian. Kedalaman ideal dan overdepth sama-sama menempatkan umpan dekat dasar. Overdepth tidak mengurangi daya tarik semata-mata, tetapi menimbulkan slack yang harus diambil ikan sebelum sinyal kambangan, getaran kuat dan kesempatan sentak. Jendela makan tidak diperpanjang. Sentakan sebelum sinyal cukup gagal karena slack; sentakan terlambat memiliki kualitas kait lebih rendah.
- Kurva 3D leader, riak, ketukan dan HUD menggunakan state simulasi, tanpa solver fisika baru. Parameter kecepatan ambil slack 0,55–1,25 m/detik dan ramp sinyal 0,15 detik merupakan tuning gameplay, bukan angka hasil pengukuran biologi; kurva geometris adalah pendekatan ringan, bukan catenary/integrasi tali eksak.
- Pengujian lokal Godot 4.8: 14 skrip regresi exit 0 tanpa error; UI 111, gameplay kedalaman Lele 77, depth 1557, Nila challenge 560 pemeriksaan, semuanya tanpa kegagalan. Pengujian rendering browser dan perangkat HP masih terpisah.
