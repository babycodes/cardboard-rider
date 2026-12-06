#!/usr/bin/env bash
# Launch Kardus Adventure with the bundled Godot 4.7.2 binary.
set -euo pipefail
GODOT="${GODOT:-/mnt/data/CLAUDE/blender-mcp/software/godot/Godot_v4.7.2-stable_linux.x86_64}"
exec "$GODOT" --path "$(dirname "$0")" "$@"
