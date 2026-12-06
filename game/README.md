# Cardboard Rider

Platformer 2D di Godot 4.7. Temukan dua pelindung tangan, dua pelindung kaki, dan satu helm. Setiap potongan langsung muncul pada kostum. Bawa kelimanya ke meja rakit untuk mengaktifkan jurus.

## Menjalankan

Dari folder `game/`, jalankan `godot --path .`. Game juga bisa dibuka dari `project.godot` di Godot Editor.

| Input | Aksi |
|---|---|
| A/D atau ←/→ | Lari dan berbalik |
| Space atau Z | Lompat. Tahan untuk melompat lebih tinggi |
| W/S atau ↑/↓ | Panjat tangga |
| E | Aktifkan kostum di meja rakit |
| J | Gunakan jurus |
| U | Ganti elemen |
| R lalu R lagi | Respawn ke checkpoint (konfirmasi 2,5 detik) |
| F2 lalu F2 lagi | Mulai ulang dan kosongkan progres (konfirmasi 2,5 detik) |
| F11 | Fullscreen |

## Rute dan jurus

1. Ambil potongan dekat titik awal, di atas peti pertama, dan setelah lubang pertama.
2. Panjat tangga dan lompat ke kanan untuk mengambil helm di platform atas.
3. Ambil pelindung kaki yang tersisa di atas peti setelah checkpoint, lalu gunakan meja rakit kedua.
4. Coba jurus pada Box Bot terakhir sebelum pintu keluar.

| Elemen | Efek |
|---|---|
| Api | Proyektil lurus yang mengurangi 1 HP |
| Es | Proyektil yang membekukan musuh biasa selama 2,2 detik dan mengurangi 1 HP. Boss utama hanya terhambat sebentar. |
| Angin | Dorongan ke atas yang dapat dipakai satu kali sampai mendarat |

Checkpoint aktif saat pemain melewati kolom di atas bendera, tidak harus menyentuhnya. Progres tersimpan di `user://save_kardus.json`. Simpanan lama tetap memakai ID untuk keempat potongan awal dan posisi checkpoint yang sama. Upgrade lama berdasarkan hitungan serpihan tidak mengaktifkan jurus secara otomatis.

## Edit karakter dan uji

Visual chibi aktif ada di `scripts/rider_visual.gd`. Ukuran badan dan pose dapat diubah di script itu. Collider terpisah ada di `scenes/player.tscn`. `scripts/player.gd` mengatur input, gerakan, dan pemanggilan pose. Aset Blender/PNG terdahulu masih tersedia di repo sebagai referensi desain.

```bash
godot --headless --path . --editor --import --quit
KARDUS_TEST=1 godot --headless --path .
```

Smoke test memakai file penyimpanan terpisah. Uji mencakup gerak, tangga, koleksi lima bagian, meja rakit, ketiga jurus, penyimpanan, checkpoint, dan pintu keluar.

## Kampanye 25 level

| Level | Area | Tantangan |
|---|---|---|
| 1–5 | Halaman Bengkel | Rakit kostum di level 1, lalu lewati rute halaman yang lebih panjang |
| 6–10 | Hutan Lipatan | Jalur bercelah dan platform bertingkat. Raja Kardus menjaga level 10 |
| 11–15 | Reruntuhan Kardus | Jalur atas dengan platform lebih tinggi dan musuh udara |
| 16–20 | Kepulauan Awan | Rute bertingkat. Ratu Layang menjaga level 20 |
| 21–25 | Kepulauan Awan | Ratu Mini dan Kometa Kertas mulai muncul |

Level 2–25 memakai tata letak deterministik berdasarkan nomor level. Tekan **E** sesudah melewati pintu untuk lanjut. Level, kostum, dan checkpoint tersimpan. Boss tanah mengirim gelombang mendatar. Boss udara menebar proyektil dari atas, dan platform arenanya memberi tempat untuk menembak balik. Pintu arena terbuka setelah boss dikalahkan.

Musuh biasa perlu **2–3 proyektil yang mengenai target**. Titik di atas kepala menunjukkan sisa nyawa. Penjaga Perisai dan Kumbang Lipat perlu 3 tembakan. Box Bot, Pot Bot, Kelinci Pegas, Pari Layang, dan Kometa Kertas perlu 2.

- **Level 11** memperkenalkan Raja Mini dan Penjaga Perisai. Raja Mini melepaskan proyektil pendek ke arah Rider.
- **Level 21** memperkenalkan Ratu Mini dan Kometa Kertas. Ratu Mini terbang dan menembakkan satu proyektil ke bawah.
- Kedua versi mini punya 3 HP dan ikut patroli sebagai musuh biasa. Save yang sudah menamatkan kampanye lama di level 20 dilanjutkan dari awal level 21.

Untuk mencoba arena tanpa mengubah save yang sedang dimainkan, buka dari folder `game/`:

```bash
KARDUS_PREVIEW_LEVEL=10 godot --path .
KARDUS_PREVIEW_LEVEL=20 godot --path .
KARDUS_PREVIEW_LEVEL=21 godot --path .
```

Uji kampanye membuka seluruh level, melanjutkan lewat pintu, memeriksa kontak kaki, dua arena, dan save akhir:

```bash
godot --headless --path . --script res://tests/campaign_smoke.gd
```
