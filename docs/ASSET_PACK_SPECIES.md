# GALATAMA — Batch 2: Aset spesies

Status (2027-01-01): implementasi dan verifikasi headless/ekspor selesai; penilaian visual dan HP fisik menunggu review. Batch 1 telah ACC oleh pemilik proyek dalam percakapan, tanpa mengubah gameplay.

## Ruang lingkup

| Ikan | Ciri model | Gerak visual |
|---|---|---|
| Nila | Tubuh pipih, sisik, garis gelap, sirip dorsal, ekor membulat | Kibasan ekor moderat |
| Lele | Tubuh memanjang, kepala lebar, kulit tanpa sisik, empat pasang sungut, sirip dorsal dan anal panjang | Gelombang tubuh lebih landai |
| Bawal air tawar | Badan dalam dan pipih, perut aksen hangat, sirip dorsal tinggi, ekor bercabang | Kibasan lebih cepat |

Semua bagian adalah geometri prosedural Godot, bukan foto datar. Warna dan relief sisik dibentuk vertex color dan shader; mata, bibir, garis insang, sungut dan sirip adalah geometri nyata. Model ini prototipe representatif, bukan model anatomi ilmiah. Varian ukuran kecil/sedang/besar adalah skala visual 0,75/1,00/1,30; **bukan** penetapan bobot/kg atau kekuatan ikan gameplay.

## File dan pemakaian

- `scripts/assets/fish_species_factory.gd`: profil bentuk, geometri, material per spesies; `create(species)` mengembalikan satu MeshInstance3D.
- `shaders/species_preview.gdshader`: deformasi ekor, sirip dan rahang bawah sederhana; sisik pada spesies terpilih.
- `scripts/assets/fish_species_actor.gd`: actor reusable dengan `configure(species)`, `set_size(index)`, `set_mode(index)`, `pose_at(time)`; +X lokal menuju kepala. Tidak mengendalikan simulasi.
- `scripts/assets/fish_species_showcase.gd` dan `scenes/assets/fish_species_showcase.tscn`: galeri terisolasi untuk pilih spesies, ukuran, 5 mode gerak (diam, berenang, menyambar/lunge, meronta, diangkat), putar, zoom, reset. Animasi menyambar berupa lunge dan deformasi rahang kecil, bukan mulut artikulasi penuh.
- `tests/check_fish_species.gd`: verifikasi 45 kombinasi, bounds, normal, mesh, parameter animasi dan kamera.

Buka scene galeri dan F6 di Godot 4.8. Actor menggunakan satu surface dan material per model aktif; shader menggerakkan geometri tanpa membangun ulang mesh setiap frame. Satu ikan aktif di galeri. Jumlah segitiga model Nila 8.064, Lele 9.336, Bawal 8.064. Belum ada pengujian FPS HP atau optimasi LOD; lakukan sebelum pemunculan banyak ikan secara serentak.

## Pengujian nyata

Base `cc65a87dbc078b0b03d8520516f1c645e33cfd65` di branch `codex/architecture-refactor`. Godot 4.8.stable.official.6b1d9928d.
- Import editor dan parser scene, runtime headless galeri: lulus, tidak ada error dilaporkan pada pengujian final.
- `godot --headless --path . --script res://tests/check_fish_species.gd`: 45 konfigurasi, 0 gagal. Pose diperiksa pada empat timestamp tetap.
- `godot --headless --path . --script res://tests/check_tackle_showcase.gd`: 18 konfigurasi, 0 gagal.
- Startup scene main menu dan training headless lulus; tidak menguji seluruh permainan.
- Web export release non-thread lulus dengan template resmi 4.8; build copy berisi galeri saja, emulasi mouse dari sentuhan aktif hanya pada copy; PWA dan overlay fullscreen gameplay tidak dibawa.
- Browser cloud membuka HTML hasil export dan menampilkan kekurangan WebGL2. Render/shader GPU, kontrol sentuh asli dan FPS fisik belum dapat diverifikasi. Native Xorg tidak tersedia karena gagal membuka socket display.
- Tidak ada perubahan pada project.godot, export preset repository, fish_model.gd, fish_profiles.gd, fishing_sim.gd, training.gd atau production workflow.

## Batas integrasi

Jangan menggantikan model Nila yang sudah dipakai demo sampai aset visual disetujui. Berat, tenaga, stamina, karakter perilaku, peluang makan, perlengkapan, dan alur memancing tetap milik simulator asli. Hubungkan asset actor ke state simulator hanya dalam Batch 6 dan uji regresi. Batch 3 setelah ACC: kolam, lapak, vegetasi dan properti arena.
