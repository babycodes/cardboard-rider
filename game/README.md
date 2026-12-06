# Cardboard Rider

Platformer 2D di Godot 4.7. Temukan dua pelindung tangan, dua pelindung kaki, dan satu helm. Setiap potongan langsung muncul pada kostum. Bawa kelimanya ke meja rakit untuk mengaktifkan jurus.

## Menjalankan

Dari folder `game/`, jalankan `godot --path .`. Game juga bisa dibuka dari `project.godot` di Godot Editor.

| Input | Aksi |
|---|---|
| A/D atau ←/→ | Lari dan berbalik |
| Space, Z, atau ↑ | Lompat. Tahan untuk melompat lebih tinggi |
| W/S atau ↑/↓ di area tangga | Panjat atau turun. Space untuk lepas dari tangga |
| ↓ atau S di tanah | Menunduk dan berjalan pelan dengan hitbox lebih rendah |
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
| Es | Proyektil yang mengurangi HP sekaligus menumpuk frost. Musuh biasa membeku pada hit ke-1, ke-2, atau ke-3 sesuai undian saat muncul. Mini-boss butuh empat hit Es dan boss utama butuh lima. |
| Angin | Dorongan ke atas satu kali sampai mendarat dan tembakan yang berputar antara Hembusan, Pusaran, dan Bilah. |


Hembusan mendorong target. Pusaran memperlambat target. Bilah lebih cepat dan dapat menembus satu target untuk mengenai target kedua. Angin tetap bisa ditembakkan saat dorongan ke atas sudah terpakai, sesuai cooldown.

Musuh bertanda **Lemah** menerima 2 damage dari elemen yang ditunjukkan. **Tahan** menunjukkan elemen yang ditolak. **Wajib** berarti hanya elemen yang ditunjukkan bisa mengurangi HP. Musuh tanpa tanda memakai damage biasa. Tembakan Es yang menghabiskan HP langsung mengalahkan musuh meski hit itu juga mencapai ambang beku.

Checkpoint aktif saat pemain melewati kolom di atas bendera, tidak harus menyentuhnya. Progres tersimpan di `user://save_kardus.json`. Simpanan lama tetap memakai ID untuk keempat potongan awal dan posisi checkpoint yang sama. Upgrade lama berdasarkan hitungan serpihan tidak mengaktifkan jurus secara otomatis.

## Edit karakter dan uji

Visual chibi aktif ada di `scripts/rider_visual.gd`. Ukuran badan dan pose dapat diubah di script itu. Collider terpisah ada di `scenes/player.tscn`. `scripts/player.gd` mengatur input, gerakan, dan pemanggilan pose. Aset Blender/PNG terdahulu masih tersedia di repo sebagai referensi desain.

```bash
godot --headless --path . --editor --import --quit
KARDUS_TEST=1 godot --headless --path .
```

Smoke test memakai file penyimpanan terpisah. Uji mencakup gerak, tangga, koleksi lima bagian, meja rakit, ketiga jurus, penyimpanan, checkpoint, dan pintu keluar.

## Nyawa dan koleksi

Tiga hati dasar masing-masing terdiri dari dua bagian. Setelah kelima bagian kostum dirakit, Rider mendapat lima poin pelindung kardus. Satu hit menghabiskan satu pelindung, lalu setiap hit setelah pelindung habis mengurangi setengah hati. Checkpoint baru, respawn lewat R atau saat nyawa habis, dan pergantian level memulihkan nyawa dan pelindung. Mengganti elemen tidak memulihkan pelindung.

Lima ikon kecil menunjukkan dua tangan, dua kaki, dan helm. Ikon redup berarti bagian belum dikumpulkan. Ikon serupa di dunia membantu mengenali bagian yang sedang diambil.

## Kampanye 100 level

| Level | Area | Boss di akhir bab |
|---|---|---|
| 1–10 | Halaman Bengkel | Raja Kardus, darat |
| 11–20 | Hutan Lipatan | Ratu Layang, udara |
| 21–30 | Reruntuhan Kardus | Golem Lipatan, darat |
| 31–40 | Kepulauan Awan | Paus Awan, udara |
| 41–50 | Tebing Selotip | Jawara Selotip, darat |
| 51–60 | Taman Lampion | Ngengat Lampion, udara |
| 61–70 | Tambang Karton | Tikus Tanah Karton, darat |
| 71–80 | Menara Angin | Naga Layang, udara |
| 81–90 | Benteng Lipatan | Ksatria Benteng, darat |
| 91–100 | Puncak Imajinasi | Burung Hantu Imajinasi, udara |

Level 2–100 memakai tata letak deterministik. Bentuk rumah, pohon, reruntuhan, pulau, dan tebing di latar juga diacak berdasarkan nomor level. Awan dan potongan kertas bergerak di kejauhan. Rute reguler punya undakan, lembah, atau tebing. Di tebing, dekati tangga dari tepian dan tahan **W** atau **↑** sampai kaki berada di atas bibir teras. Lepas tombol naik, lalu lompat ke kanan. Tekan **E** setelah melewati pintu untuk lanjut. Setiap level kelipatan lima berujung pada boss. Level 5, 15, 25, dan seterusnya punya rute lebih panjang, checkpoint, dan mini-boss di ujungnya. Boss utama tetap di level 10, 20, sampai 100. Semua boss mengunci pintu sampai kalah. Versi kecil tiap boss dari level 5 sampai 95 muncul di level berikutnya sebagai musuh biasa.


## Cara membaca jurus boss

Mini-boss memiliki **dua lapisan nyawa**, sedangkan boss utama memiliki **tiga**. Bar terpisah di HUD menunjukkan lapisan yang masih utuh. Saat satu lapisan pecah, boss berhenti sebentar lalu menambah pola serangan baru. Pintu terbuka setelah lapisan terakhir habis.

- **Tembakan Bidik.** Bidikan mengikuti hitbox Rider saat boss bersiap. Garis menjadi lebih terang saat arah terkunci. Setelah itu, pindah dari garis untuk menghindar.
- **Rentetan.** Boss menembak menyebar dengan satu proyektil tepat ke pusat bidikan yang terkunci.
- **Gelombang Tanah.** Boss darat menembak sepanjang lantai ke arah Rider. Lompat ke undakan rendah atau pakai Angin untuk melompati jalur gelombang.
- **Hujan Kardus.** Pada fase terakhir, tiga garis vertikal menunjukkan tempat proyektil akan turun. Geser ke luar garis atau berlindung di bawah dek tengah. Dek atas juga membantu menyamakan tinggi untuk menembak boss udara.

Musuh biasa tumbang setelah **2–3 proyektil yang mengenai target**. Titik di atas kepala menunjukkan sisa nyawa. Penjaga Perisai, Kumbang Lipat, dan versi mini perlu tiga tembakan. Box Bot, Pot Bot, Kelinci Pegas, Pari Layang, dan Kometa Kertas perlu dua.

Save lama tetap menyimpan level dan kostum. Checkpoint dari versi kampanye 100 level kembali ke awal level sekali bila posisinya ada di level mini-boss yang sekarang diperpanjang. Save dari sebelum perubahan tata letak vertikal juga mereset checkpoint level 2 ke atas. Kampanye lama yang sudah tamat dilanjutkan dari level 21 atau 26 sesuai versi sebelumnya.

Untuk mencoba mini-boss pertama atau arena terakhir dari `game/` tanpa mengubah save utama:

```bash
KARDUS_PREVIEW_LEVEL=5 godot --path .
KARDUS_PREVIEW_LEVEL=100 godot --path .
```

Uji kampanye memuat 100 level, memakai input untuk menyeberang dan memanjat, menguji 20 arena, serta memeriksa versi mini, penyimpanan, dan perpindahan level. Uji juga mencakup lompatan dengan tombol atas, menunduk di bawah langit-langit, dan damage setengah hati.

```bash
godot --headless --path . --script res://tests/campaign_smoke.gd
```

Uji pertarungan elemen, proyektil Angin, dan lawan bertanda:

```bash
godot --headless --path . --script res://tests/element_smoke.gd
```

Uji khusus arena, bidikan, fase, dan perlindungan platform:

```bash
godot --headless --path . --script res://tests/boss_combat_smoke.gd
```
