# GALATAMA Asset Pack — Tahap 1: Peralatan Pancing

**Status:** Implementasi awal aset prosedural dibuat di branch kerja; perlu dibuka dan diperiksa di Godot Editor sebelum dinyatakan lulus visual.
**Engine:** Godot 4.8, GL Compatibility
**Metode:** Native Godot GDScript + primitive/procedural meshes. Blender tidak digunakan.

## Master style

Aset mengikuti bahasa visual demo GALATAMA yang sudah ada:
- Palet karbon gelap kehijauan, grip hitam, logam gunmetal, aksen emas redup.
- Pencahayaan hangat, ambient hijau, dan tone mapping filmic.
- Material realistis yang konsisten dengan joran, reel, kambangan, dan serok yang sudah dirakit dalam `scripts/training.gd`.
- Tidak mengganti master style demo.

## Isi tahap 1

| Aset | Implementasi |
|---|---|
| Joran | Blank meruncing, grip EVA, foregrip, reel seat, ferrule/trim, kaki dan ring guide bertingkat |
| Reel spinning | Body, stem, spool, lips, line wraps, bail wire, rotor arms, drag knob dan crank handle |
| Senar | Jalur dari tip ke rig, leader terpisah, material tipis |
| Kail | Eye, shank, bend, point dan barb dibuat sebagai geometri terpisah |
| Kambangan | Antena, band warna, badan dan batang bawah |
| Pemberat | Split-shot/inline weight sebagai objek terpisah |
| Umpan | Pellet/dough bait yang dapat diganti |
| Serok | Rangka, gagang, dan mesh bag konis |
 
## File

- `scripts/assets/fishing_tackle_factory.gd`: factory reusable untuk membuat set alat.
- `scripts/assets/fishing_tackle_showcase.gd`: scene preview terisolasi untuk memeriksa aset tanpa mengubah gameplay.
- `scenes/assets/fishing_tackle_showcase.tscn`: scene showcase.

## Membuka preview

Buka proyek di Godot 4.8 lalu jalankan scene:
`res://scenes/assets/fishing_tackle_showcase.tscn`

Scene ini hanya preview aset. Belum mengganti objek yang dipakai oleh `training.gd`.

## Batasan kualitas yang perlu diperiksa

Aset ini adalah model prosedural awal dari geometri Godot. Ia bukan hasil scan produk atau model high-poly hasil sculpt. Detail yang terlihat dibuat dari komponen geometri nyata, bukan sprite/ilustrasi. Sebelum produksi aset berikutnya, periksa:
- Siluet dan proporsi joran serta reel pada close-up.
- Guide ring dan posisi senar terhadap ring.
- Ukuran eye, barb, dan point kail.
- Keterbacaan kambangan dan pemberat.
- Bentuk jaring serok.
- Kinerja pada perangkat target.

Jika perlu detail mikro tambahan, tingkatkan mesh dan material secara terukur. Jangan menambah polygon atau material tanpa manfaat visual yang terlihat di jarak kamera game.

## Integrasi gameplay

Jangan mengubah `training.gd`, `fishing_sim.gd`, tuning, atau scene latihan pada tahap asset ini. Factory harus tetap reusable; scene showcase tidak dipanggil dari gameplay sampai diperiksa dan disetujui.

## Tahap aset berikutnya

1. Penyempurnaan close-up dan varian joran/reel.
2. Varian kail, simpul, leader, swivel dan pemberat.
3. Varian kambangan.
4. Umpan dan essen.
5. Varian spesies ikan Nila, Lele, Bawal.
6. Kolam, lapak, karakter pemandu, menu dan UI tutorial.
