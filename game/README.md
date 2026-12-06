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
| Api | Proyektil lurus yang mengalahkan Box Bot |
| Es | Proyektil yang membekukan Box Bot selama 2,2 detik |
| Angin | Dorongan ke atas yang dapat dipakai satu kali sampai mendarat |

Checkpoint aktif saat pemain melewati kolom di atas bendera, tidak harus menyentuhnya. Progres tersimpan di `user://save_kardus.json`. Simpanan lama tetap memakai ID untuk keempat potongan awal dan posisi checkpoint yang sama. Upgrade lama berdasarkan hitungan serpihan tidak mengaktifkan jurus secara otomatis.

## Edit karakter dan uji

Visual chibi aktif ada di `scripts/rider_visual.gd`. Ukuran badan dan pose dapat diubah di script itu. Collider terpisah ada di `scenes/player.tscn`. `scripts/player.gd` mengatur input, gerakan, dan pemanggilan pose. Aset Blender/PNG terdahulu masih tersedia di repo sebagai referensi desain.

```bash
godot --headless --path . --editor --import --quit
KARDUS_TEST=1 godot --headless --path .
```

Smoke test memakai file penyimpanan terpisah. Uji mencakup gerak, tangga, koleksi lima bagian, meja rakit, ketiga jurus, penyimpanan, checkpoint, dan pintu keluar.
