# Kardus Adventure — Vertical Slice

Platformer 2D di Godot 4.7 berdasarkan `PANDUAN_PRODUKSI.md`. Satu rute halaman:
mulai sebagai anak tanpa armor, kumpulkan 3 serpihan kardus, rakit kostum di meja,
lewati Box Bot, aktifkan checkpoint, dan keluar lewat pintu.

## Menjalankan

```bash
./play.sh                 # atau:
godot --path .
```

Godot 4.7.2 portable ada di `../../software/godot/Godot_v4.7.2-stable_linux.x86_64`
(path lengkap: `/mnt/data/CLAUDE/blender-mcp/software/godot/`).

## Kontrol

| Input | Aksi |
|---|---|
| A/D atau ←/→ | Jalan |
| Space / Z | Lompat (ada coyote time + jump buffer) |
| W/S atau ↑/↓ | Panjat tangga |
| E | Interaksi (meja rakit) |
| R | Respawn ke checkpoint |
| F2 | Mulai ulang run (hapus progres) |
| F11 | Fullscreen |

## Alur

1. Ambil **Shard1** di dekat start, **Shard2** di atas peti, **Shard3** setelah lubang.
2. Di meja rakit (x≈1400) tekan **E** → `armor_stage` naik 0→1, animasi `Unlock`.
3. Lewati **Box Bot** (lompat di atasnya untuk melipatnya, sentuhan samping = 1 hati).
4. Opsional: panjat tangga ke platform atas (ada shard bonus); **Checkpoint** ada di ground.
5. Sentuh **Exit** → panel LEVEL SELESAI.

Hati: 3. Habis → respawn di checkpoint. Jatuh ke lubang → respawn di checkpoint.
Progres (`shards`, `armor_stage`, checkpoint) tersimpan otomatis di
`user://save_kardus.json` (`~/.local/share/godot/app_userdata/Kardus Adventure/`).

## Yang sudah diimplementasikan

- State terpisah **Grounded / Airborne / Climbing** (gravitasi mati saat panjat).
- Progres `shards` dan `armor_stage` terpisah; ambang 3/6/9/12 sudah disiapkan.
- Sprite per tahap armor 0–4 (Idle, Walk, Run, Jump, Land, Climb, Unlock) hasil ekspor Blender.
- Collision terpisah dari gambar; platform satu arah; tangga Area2D; lubang mematikan.
- Shard, meja rakit, checkpoint, exit, Box Bot patroli + stomp, HUD, save/load.
- Parallax dua lapis dari `level_kit`, audio satu-shot (collect/jump/land/hit/unlock).

## Struktur

```
game/
  project.godot
  scenes/      main, player, box_bot, shard, workbench, checkpoint, exit, hud
  scripts/     level, player, box_bot, game_state (autoload), sfx, ...
  assets/
    sprites/rider/   175 frame (5 tahap × 7 aksi)
    sprites/box_bot/ 11 frame
    level/           background, terrain, props, fx, ui, audio dari level_kit
```

## Regenerasi sprite dari Blender

Dari folder paket (`cardboard rider/`):

```bash
BLENDER=/mnt/data/CLAUDE/blender-mcp/software/blender-5.3.0-linux-x64/blender
$BLENDER -b characters/Kardus_Rider.blend --python-exit-code 1 \
  --python export_sprites.py -- Run 1 11 2 0 game/assets/sprites/rider
```

Argumen: `ACTION START END STEP STAGE OUT`. Ekspor ulang dengan `STAGE` 0–4.

## Debug

| Env | Fungsi |
|---|---|
| `KARDUS_TEST=1` | Smoke test headless: shard, workbench, tangga, checkpoint, exit |
| `KARDUS_SHOT=1` | Ambil `user://shot.png` lalu keluar |
| `KARDUS_SHOT_POS=x,y` | Teleport pemain sebelum screenshot |
| `KARDUS_STAGE=n` | Paksa tahap armor untuk screenshot |

```bash
KARDUS_TEST=1 /mnt/data/CLAUDE/blender-mcp/software/godot/Godot_v4.7.2-stable_linux.x86_64 \
  --headless --path .
```

## Belum dikerjakan (lanjutan sesuai panduan)

- Tahap armor 2–4 di level (ambang 6/9/12, kemampuan dorong kotak, helm/parallax imajinasi).
- Scout/Guard/Beetle Bot/Box King dan pola Glide/Block/Charge/Stomp.
- Bengkel top-down (`CharacterBody2D` floating mode).
- TileMap, HUD/menu final, musik, dan playtest tuning.
