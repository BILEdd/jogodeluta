"""Renderiza cada plano das cutscenes (lendo os mesmos valores do CutsceneController).
Uso: blender -b -P render_storyboard.py -- <pasta>"""
import bpy, math, os, sys, re, json, mathutils
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
src=open(os.path.join(HERE,"render_previews.py")).read().split("clear(); glove(); scene")[0]
exec(src.replace("__file__",repr(os.path.join(HERE,"render_previews.py"))))
full=open(os.path.join(HERE,"render_previews.py")).read(); exec(full[full.index("def posed"):full.index("SHEETS=")])
lua=open(os.path.join(HERE,"..","..","src","client","Controllers","CutsceneController.luau")).read()
block=lua[lua.index("local SCENES"):lua.index("local CutsceneController")]
shots=[]; scene_name=None
for line in block.splitlines()[1:]:
    m=re.match(r"\t(\w+) = \{",line)
    if m: scene_name=m.group(1); continue
    m=re.search(r'shot\(([\d.]+), V\(([^)]*)\), V\(([^)]*)\), "(\w+)", (\d+), (\d+)(.*)\),',line)
    if m:
        t,a,b,look,f0,f1,rest=m.groups(); txt=re.search(r'"([^"]*)"',rest)
        v=lambda s:[float(x) for x in s.split(",")]
        shots.append(dict(scene=scene_name,time=float(t),a=v(a),b=v(b),look=look,fov=(int(f0)+int(f1))/2,text=txt.group(1) if txt else "",cut="true" in rest))
POSE={"Despertar":[("Equip",0),("Equip",1.1),("Equip",1.8),("Equip",2.3)],
      "Demonstracao":[("Idle",0)]*5,"Especial":[("Special",0.6),("Special",1.0),("Special",1.6),("Special",2.3),("Special",3.0)]}
count={}
for s in shots:
    i=count.get(s["scene"],0); count[s["scene"]]=i+1
    clear(); scene((384,216)); bpy.context.scene.cycles.samples=8
    pose=sample(A[POSE[s["scene"]][i][0]],POSE[s["scene"]][i][1]); posed(pose,0)
    c,_=fk(pose)
    part={"hand":"RightHand","head":"Head","body":"HRP"}[s["look"]]
    focus=C@mathutils.Vector(c[part][:3,3].tolist())
    pos=C@mathutils.Vector([(x+y)/2 for x,y in zip(s["a"],s["b"])])
    cam(pos,focus); d=bpy.context.scene.camera.data; d.sensor_fit='VERTICAL'; d.angle_y=math.radians(s["fov"])
    s["file"]=f'{s["scene"]}_{i}.png'; shot(os.path.join(OUT,s["file"]))
json.dump(shots,open(os.path.join(OUT,"shots.json"),"w"))
