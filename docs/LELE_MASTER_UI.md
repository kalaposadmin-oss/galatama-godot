# Tutorial Lele — Master UI Nila

- Lele menggunakan turunan `ui/tutorial/nila_intro.gd`: panel, Inter, warna emas, mentor Kak Bima, kamera model dan skala/hit-testing yang sama. Nila tidak diubah.
- Lima layar: kenalan, karakter ikan (mesh Lele), rangkaian (model 3D yang ada), demonstrasi tiga keadaan, praktik tiga titik.
- Diagram penampang 2D dinamis adalah alat pengajaran, bukan pengganti scene memancing. State pengukuran berasal dari `systems/fishing/pond_depth.gd`: pemberat ukur berat, pendek menenggelamkan, panjang membuat kendur, tepat tegak.
- Saat setelan berubah, pemain harus mengukur ulang. Lulus tiap titik hanya jika state tegak. Hasil akhir dikirim ke scene praktik yang sudah tersedia melalui meta `lele_rig_length`.
- Mouse, sentuhan langsung (termasuk geser), dan keyboard: panah, Enter, Space. Tidak mengaktifkan emulasi mouse global.
- `tests/check_lele_depth_ui.gd`: 75 pemeriksaan lokal headless Godot 4.8 dengan empat ukuran viewport pada salinan uji lokal, termasuk model, input sintetis, batas navigasi dan tiga titik. CI menjalankan tes check_*.gd pada repo aktual.
- Belum termasuk evaluasi visual akhir yang setara Nila, penyesuaian kedalaman saat memancing, dan pengujian fisik pada HP.
- Jangan mengubah gameplay Nila atau deploy production.
