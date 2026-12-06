# Kardus Adventure

Seorang anak bermain di halaman. Saat menemukan serpihan kardus, ia mulai merakit kostum. Setiap bagian baru mengubah siluet anak dan membuka satu cara bergerak atau berinteraksi. Setelah helm terpasang, halaman yang sama mulai terlihat seperti benteng kardus dalam imajinasinya.

## 1. Tetapkan format level pertama

Pakai side-scroller sebagai mode utama. Kiri dan kanan menggerakkan karakter, tombol lompat memberi gerakan vertikal, dan atas serta bawah dipakai di tangga atau untuk menembus platform satu arah. Sebagai opsi lanjutan, ruangan bengkel bisa memakai kamera top-down dengan gerak bebas empat arah.

| Input | Mode platform | Mode bengkel top-down |
|---|---|---|
| Kiri / kanan | Jalan atau lari | Jalan kiri atau kanan |
| Atas / bawah | Panjat atau turun tangga. Bawah + lompat bisa menembus platform satu arah | Jalan ke atas atau bawah |
| Lompat | Lompat. Gunakan buffer input dan sedikit toleransi setelah meninggalkan tepian | Dipakai untuk interaksi bila desain ruangan memerlukannya |
| Interaksi | Rakitan, checkpoint, pintu | Rakitan, NPC, pintu |

Pisahkan status `Grounded`, `Airborne`, dan `Climbing`. Saat berada di tangga, hentikan gravitasi dan keluar dari mode panjat ketika pemain melompat atau meninggalkan area tangga. Kalau memakai Godot, gunakan `CharacterBody2D` dengan `MOTION_MODE_GROUNDED` di level platform dan `MOTION_MODE_FLOATING` di bengkel top-down. Di mode top-down, normalisasi input diagonal dan pakai sprite depan, belakang, serta samping sesuai arah terakhir.

## 2. Rancang progres kardus

Angka di bawah adalah target playtest awal. Simpan `shards` dan `armor_stage` sebagai dua nilai terpisah. Gunakan total serpihan sebagai syarat, lalu naikkan tahap saat pemain berinteraksi dengan meja rakit. Dengan begitu, pemain bisa melihat dulu serpihan yang ia kumpulkan sebelum kostum berubah.

| Tahap | Syarat total | Tampilan | Kemampuan contoh |
|---|---:|---|---|
| 0 | 0 | Anak biasa memakai hoodie dan sepatu | Jalan, lompat, panjat |
| 1 | 3 | Pelindung pergelangan tangan dan sepatu | Pijakan stabil pada panel kardus yang goyah |
| 2 | 6 | Pelat dada dan pelindung bahu | Dorong kotak ringan untuk membuka jalan |
| 3 | 9 | Helm karakter | Sorot petunjuk dan platform yang hanya muncul dalam imajinasi |
| 4 | 12 | Aksesori khas | Rider memakai sabuk dan panel punggung, Scout membuka glider, Guard memakai perisai |

Saat tahap naik, mainkan animasi `Unlock`, efek `spark`, dan audio `armor_unlock`. Sesudah tahap 3, lapisan parallax baru dan perubahan palet bisa membuat pemain melihat halaman biasa berubah menjadi Benteng Kardus. Pertahankan posisi platform yang sama saat transisi agar rute tetap terbaca.

## 3. Buka file karakter di Blender

Enam file di folder `characters/` dibuat sebagai rig cutout 2D dengan geometri datar, warna polos, dan kamera ortografis di bidang XY. Setiap file membawa referensi tampak depan, kanan, dan belakang yang tertanam. Rig awal menghadap kanan. Render arah kiri dengan membalik sprite di engine. Untuk aksesori asimetris yang harus tetap pada tangan tertentu, ekspor versi kiri tersendiri pada tahap polish.

| File | Aksi khas atau properti |
|---|---|
| `Kardus_Rider.blend` | Sabuk dan panel punggung. Dipakai untuk uji progres utama |
| `Scout.blend` | `Glide` dan tulang untuk glider |
| `Guard.blend` | `Block` dan perisai |
| `Box_Bot.blend` | `Hop` dan kaki lipat |
| `Beetle_Bot.blend` | `Charge` dan cangkang |
| `Box_King.blend` | `Stomp` dan tulang jubah |

1. Buka salah satu file. Pilih armature `Rig_...` di Outliner.
2. Untuk anak, buka **Object Properties → Custom Properties → armor_stage**. Nilai `0` memperlihatkan baju biasa, nilai `4` memperlihatkan kostum lengkap. Robot menggunakan tahap `4`.
3. Untuk mengganti gerakan, buka **Dope Sheet → Action Editor**. Pilih aksi, sesuaikan frame timeline dengan durasinya, lalu putar. Siklus yang tersimpan dimulai dari frame 1. Aksi dasar mencakup `Idle`, `Walk`, `Run`, `Jump`, `Land`, `Attack`, `Hurt`, `Climb`, dan `Unlock`.
4. Untuk melihat referensi, temukan **REFERENCE | Front - Right - Back** di Outliner. Aktifkan **Overlays → Extras** dan pan ke kanan atau pilih `Packed turnaround` lalu frame selection. Kamera sprite tidak mengambil lembar ini.
5. Untuk polish, edit geometri di `ART` dan `ARMOR` tanpa mengganti nama tulang. Mulai dari helm, wajah, dan siluet kostum. Uji siku, lutut, dan urutan layer pada pose ekstrem.

Guard memiliki perisai yang dipasang ke tulang lengan yang terlihat di rig 2D. Untuk animasi khusus sisi kiri dan kanan, gunakan tangan kiri seperti lembar referensi sebagai acuan anatomi.

## 4. Sambungkan Claude Code, DeepSeek, dan Blender MCP

### Periksa koneksi yang sudah kamu pasang

Di Blender, buka sidebar lewat **N** dan periksa tab add-on Blender MCP. Aktifkan server jika add-on versimu menampilkan tombol untuk memulainya. Dari terminal Ubuntu, jalankan di root proyek:

```bash
claude mcp list
claude
```

Di Claude Code, jalankan `/mcp` dan lihat status Blender. Mulai dengan meminta inventaris scene aktif. Nama tool dapat berbeda sesuai versi add-on. Buka satu file di Blender dan baca respons sebelum meminta perubahan. [Dokumentasi Blender MCP](https://github.com/ahujasid/mcp-for-blender)

### Pakai DeepSeek sebagai model di Claude Code bila diperlukan

Claude Code menjadi klien yang mengatur MCP. DeepSeek bisa menjadi model yang menjawab dan memilih tool melalui API kompatibel Anthropic. Gunakan subshell supaya pengaturan hanya berlaku untuk sesi ini. Petunjuk ini memakai layanan API DeepSeek, dengan nama model yang tercantum saat panduan dibuat.

```bash
(
  read -rsp 'DeepSeek API key: ' deepseek_secret
  printf '\n'
  export ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic
  export ANTHROPIC_AUTH_TOKEN="$deepseek_secret"
  unset deepseek_secret ANTHROPIC_API_KEY
  export ANTHROPIC_MODEL=deepseek-flash
  export ANTHROPIC_DEFAULT_SONNET_MODEL=deepseek-flash
  export ANTHROPIC_DEFAULT_OPUS_MODEL=deepseek-flash
  export ANTHROPIC_DEFAULT_HAIKU_MODEL=deepseek-flash
  export CLAUDE_CODE_SUBAGENT_MODEL=deepseek-flash
  claude
)
```

Mulai dengan prompt inspeksi. Jika versi klien atau model tidak dapat menerima gambar, ambil tangkapan dari Blender untuk ditinjau sendiri dan lanjutkan dengan deskripsi tertulis. Bila tool Blender tidak tersedia di sesi DeepSeek, pakai sesi Claude Code yang koneksinya bekerja untuk eksekusi dan pakai DeepSeek untuk merinci spesifikasi serta meninjau Python. [Panduan DeepSeek untuk Claude Code](https://api-docs.deepseek.com/quick_start/agent_integrations/claude_code/)

## 5. Prompt yang bisa langsung ditempel

### A. Audit satu file lewat Blender MCP

```text
Gunakan Blender MCP untuk membaca scene aktif dari Kardus_Rider.blend.
Laporkan nama file, jumlah armature dan tulang, daftar action beserta rentang
frame, status gambar referensi tertanam, dan koleksi masing-masing tahap
armor_stage. Periksa orientasi kamera dan transparansi render. Baca saja
pada langkah ini.
```

### B. Polish Kardus Rider sebagai patokan

```text
Kerjakan satu karakter, Kardus Rider. Gunakan gambar Packed turnaround
dalam scene sebagai acuan bentuk helm, dada, sepatu, dan panel punggung.
Simpan salinan kerja sebagai characters/Kardus_Rider_v02.blend. Kerjakan
cutout 2D di bidang XY dan pakai armature yang ada. Pertahankan nama tulang,
kamera, dan properti armor_stage 0–4. Rapikan bentuk baju dan wajah agar lebih
dekat referensi. Saat armor_stage=0, seluruh peralatan harus tersembunyi.
Uji pose Run dan Jump pada armor_stage 0 dan 4. Periksa sambungan siku dan
lutut, batas kamera, posisi telapak, serta urutan layer tangan dan armor.
Simpan setelah uji render, lalu laporkan file yang benar-benar dibuat.
```

### C. Rapikan animasi untuk engine

```text
Perbaiki Idle, Run, Jump, Land, Attack, Hurt, Climb, dan Unlock pada Kardus
Rider. Gunakan in-place animation. Gerak dunia dan collision ada di engine.
Buat Run dan Climb sebagai loop, hindari frame penutup ganda saat ekspor.
Untuk Jump, pisahkan pose lepas landas, puncak, dan jatuh. Untuk Attack,
letakkan marker IMPACT pada pose kontak. Uji ekspor satu set PNG RGBA
dengan pivot dan ukuran kanvas yang konsisten.
```

### D. Produksi Scout, Guard, dan ketiga robot

```text
Pakai file .blend masing-masing karakter dan pertahankan kamera, pola nama
action, serta pivot dari standar Kardus Rider. Kerjakan satu per satu.
Scout: Glide dan sayap yang jelas saat membuka.
Guard: Block dan grip perisai. Cek sisi kiri referensi.
Box Bot: Hop dengan squash pada kaki lipat.
Beetle Bot: Charge dengan ancang-ancang yang mudah dibaca.
Box King: Stomp dengan persiapan, IMPACT, dan fase pulih.
Simpan hasil sebagai salinan versi baru per karakter. Buka ulang dan render
setidaknya satu frame pose khas dari setiap file yang selesai.
```

### E. Rakit level pertama

```text
Buat vertical slice platformer 2D orisinal di Godot dengan aset dari
level_kit dan exports. Bangun satu rute halaman: mulai sebagai anak tanpa
armor, ambil tiga serpihan, pakai meja rakit, panjat satu tangga, hadapi
Box Bot, sentuh checkpoint, dan masuk pintu keluar. Buat input map, pisahkan
Grounded / Airborne / Climbing, pakai collision tiles terpisah dari gambar,
dan simpan shards serta armor_stage. Buat save/load sederhana dan uji
respawn, transisi kostum, dan perpindahan animasi. Tambahkan bengkel top-down
setelah alur ini bisa dimainkan dari awal sampai keluar.
```

## 6. Ekspor dan masukkan sprite ke engine

Folder `exports/` berisi pose contoh untuk enam karakter, lima tahap Kardus Rider, dan enam sampel gerakan Run untuk tahap 4. Ekspor aksi lain memakai perintah ini dari folder paket:

```bash
blender -b characters/Kardus_Rider.blend --python-exit-code 1 \
  --python export_sprites.py -- Run 1 12 2 4 exports/run
```

Argumen setelah `--` adalah **ACTION START END STEP STAGE OUT**. Untuk loop, contoh tersebut merender frame 1, 3, 5, 7, 9, 11. Aksi `Run` punya pose penutup di frame 13 yang sama dengan pose awal sehingga frame 13 tidak disertakan. Gunakan ukuran 512×512 dan titik pijak kira-kira **(256, 474)** dari pojok kiri atas untuk semua frame. Di Godot, dengan `AnimatedSprite2D.centered=true`, gunakan offset sekitar **(0, -218)** pada skala 1 agar titik pijak gambar sejajar dengan origin node. Skala node visual terpisah dari collision menurut ukuran karakter yang kamu inginkan. Uji posisi di game karena batas visual sol sepatu bisa bergeser sedikit antarpose.

Di `level_kit/`, PNG siap diimpor dan SVG bisa diedit. Latar memiliki layer jauh dan tengah. Buat collision untuk ground dan peti, pakai platform satu arah untuk `platform`, dan pakai `Area2D` untuk tangga, serpihan, checkpoint, meja rakit, serta pintu. WAV berisi efek ambil, lompat, mendarat, benturan kardus, dan membuka kostum.

## 7. Urutan produksi berikutnya

1. **Uji mekanik** dengan Rider tahap 0 dan 1, satu level, satu musuh, serta checkpoint.
2. **Buat seluruh progres** sampai tahap 4, tambah transisi imajinasi, lalu uji save dan respawn.
3. **Tambah variasi karakter** dari Scout dan Guard, kemudian pola Charge dan Stomp.
4. **Tambah bengkel top-down** setelah kendali platform terasa enak. Buat rig atau sprite berjalan depan dan belakang dari referensi. Paket ini menyediakan rig samping dan referensi kedua arah tersebut.
5. **Polish rilis** dengan animasi final, variasi tile, HUD dan menu, musik latar, serta playtest. Tes animasi kiri dan kanan pada karakter berperalatan asimetris.

File dibuat dan diuji membuka di Blender 4.3.2. Rig dan ilustrasi cutout adalah versi produksi awal yang menyederhanakan detail gambar referensi. Nilai kemampuan, harga serpihan, dan gerakan di atas masih bisa dituning saat playtest.
