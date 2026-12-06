"""Render an action from a .blend: blender -b FILE --python export_sprites.py -- ACTION START END STEP STAGE OUT."""
from pathlib import Path
import sys
import bpy

action_name, first, last, stride, stage, directory = sys.argv[sys.argv.index("--")+1:]
first, last, stride, stage = map(int,(first,last,stride,stage))
if not (1 <= first <= last and stride > 0 and 0 <= stage <= 4):
    raise ValueError("Expected 1 <= START <= END, STEP > 0, and STAGE between 0 and 4")
scene = bpy.context.scene
rig, = (obj for obj in scene.objects if obj.type == "ARMATURE")
action = bpy.data.actions[action_name]
if first < action.frame_range[0] or last > action.frame_range[1]:
    raise ValueError(f"{action_name} uses frames {tuple(action.frame_range)}")
rig.animation_data.action = action
rig["armor_stage"] = stage
rig.update_tag()
scene.render.film_transparent = True
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
output = Path(directory).resolve()
output.mkdir(parents=True,exist_ok=True)
for frame in range(first,last+1,stride):
    scene.frame_set(frame)
    bpy.context.view_layer.update()
    scene.render.filepath = str(output / f"{scene.name}_S{stage}_{action.name}_{frame:03}.png")
    bpy.ops.render.render(write_still=True)
