"""Isolated Web export of the lapak rig or two-neighbour arena review."""
from pathlib import Path
import argparse
import gzip
import json
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SCENE = "scenes/assets/angler_lapak_test.tscn"
SOURCES = [SCENE, "scenes/main_menu.tscn", "project.godot", "export_presets.cfg"]
SOURCES += [f"scripts/{name}.gd" for name in ("training","fishing_sim","fish_profiles",
            "fish_model","fishing_hud","main_menu","main_menu_hud")]
SOURCES += [f"scripts/arena/study/{name}.gd" for name in ("angler","grip","outfit","portrait",
            "surface","lapak_arms","lapak_test")]
SOURCES += [f"shaders/{name}.gdshader" for name in ("angler_study","bank","pond","fish")]
SOURCES += ["assets/"+name+suffix for name in ("arena_atlas.webp","shore.png","nila.png",
            "Inter-Regular.ttf","Inter-Bold.ttf","Montserrat-BoldItalic.ttf") for suffix in ("",".import")]


def build(dest, runtime, neighbors=False):
    scene = "scenes/assets/galatama_neighbors.tscn" if neighbors else SCENE
    sources = list(SOURCES)
    test_script = "tests/check_lapak_rig.gd"
    title = "Lapak Uji"
    marker = b"lapak_test"
    if neighbors:
        sources = [p for p in sources if p != SCENE and not p.endswith(("/lapak_arms.gd","/lapak_test.gd"))]
        sources += [scene] + [f"scripts/arena/neighbor_{name}.gd" for name in ("venue","anglers","controls","training")]
        test_script = "tests/check_neighbor_arena.gd"
        title = "Arena Galatama"
        marker = b"neighbor_training"
    version = subprocess.check_output(["godot","--version"],text=True).strip()
    if not version.startswith("4.8."):
        raise RuntimeError("Godot 4.8 required")
    dest.mkdir(parents=True,exist_ok=True)
    if any(dest.iterdir()):
        raise RuntimeError("Output must be empty")
    with tempfile.TemporaryDirectory(prefix="lapak-") as temp:
        tmp = Path(temp)
        for path in sources:
            (tmp/path).parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(ROOT/path,tmp/path)
        # Preview only: the menu's training route opens the test lapak.
        shutil.copyfile(tmp/scene,tmp/"scenes/training.tscn")
        cfg = re.sub(r'run/main_scene=.*',f'run/main_scene="res://{scene}"',(tmp/"project.godot").read_text())
        (tmp/"project.godot").write_text(re.sub(r'config/name=.*',f'config/name="GALATAMA — {title}"',cfg))
        preset = (tmp/"export_presets.cfg").read_text()
        # Preserve the original mobile shell for the runtime-template path.
        head = re.search(r'html/head_include="(.*)"',preset).group(1)
        preset = preset.replace("progressive_web_app/enabled=true","progressive_web_app/enabled=false")
        (tmp/"export_presets.cfg").write_text(preset)
        # Single imported texture tier; no duplicated desktop/mobile compressed copies.
        for asset, limit in (("shore.png",1536),("nila.png",1024),("arena_atlas.webp",1024)):
            path = tmp/"assets"/(asset+".import")
            imp = path.read_text()
            imp = re.sub(r"process/size_limit=\d+",f"process/size_limit={limit}",imp)
            imp = re.sub(r"compress/mode=\d+","compress/mode=0",imp)
            path.write_text(imp)
        def run(*args):
            result = subprocess.run(["godot","--headless","--path",str(tmp),*args],
                text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180)
            print(result.stdout)
            if result.returncode or re.search(r"SCRIPT ERROR|Parse Error|^ERROR:",result.stdout,re.M):
                raise RuntimeError(f"Godot failed: {args}")
        run("--editor","--import","--quit")
        run("--script",str(ROOT/test_script))
        run("--quit-after","30")
        if runtime:
            manifest = json.loads((runtime/"build-manifest.json").read_text())
            if manifest["godot"]!=version:
                raise RuntimeError("Engine mismatch")
            run("--export-pack","Web",str(dest/"index.pck"))
            for filename in ("index.js","index.wasm.bin","index.audio.position.worklet.js",
                             "index.audio.worklet.js","index.icon.png","index.apple-touch-icon.png","index.png"):
                if manifest["files"][filename]!=(runtime/filename).stat().st_size:
                    raise RuntimeError(f"Runtime size mismatch: {filename}")
                shutil.copyfile(runtime/filename,dest/filename)
            raw = gzip.decompress((dest/"index.wasm.bin").read_bytes())
            html = (runtime/"index.html").read_text()
            if not raw.startswith(b"\0asm") or f'"index.wasm":{len(raw)}' not in html or "GODOT_THREADS_ENABLED = false" not in html:
                raise RuntimeError("Invalid runtime")
            html=html.replace("</head>",head+"</head>").replace("Galeri Ikan",title)
        else:
            run("--export-release","Web",str(dest/"index.html"))
            raw=(dest/"index.wasm").read_bytes()
            (dest/"index.wasm.bin").write_bytes(gzip.compress(raw,mtime=0))
            (dest/"index.wasm").unlink()
            loader=(ROOT/"tools/gallery_web_loader.js").read_text().replace("__WASM_BYTES__",str(len(raw)))
            html=(dest/"index.html").read_text().replace('<script src="index.js">','<script>'+loader+'</script><script src="index.js">')
            html=html.replace("engine.startGame({","Promise.race([engine.startGame({").replace(
                "}).then(() => {\n\t\t\tsetStatusMode('hidden');",
                "}), galleryLoadingDeadline]).then(() => {\n\t\t\tclearTimeout(galleryLoadingTimer);\n\t\t\tsetStatusMode('hidden');")
        pck=(dest/"index.pck").read_bytes()
        if not pck.startswith(b"GDPC") or marker not in pck or b"fishing_sim" not in pck or b"arena_showcase" in pck:
            raise RuntimeError("Unexpected preview pack")
        html=re.sub(r'"index.pck":\d+',f'"index.pck":{len(pck)}',html)
        html=html.replace("Galeri belum siap","Lapak belum siap")
        html=html.replace("const engine = new Engine","GODOT_CONFIG.persistentPaths = [];\nconst engine = new Engine")
        # Original fullscreen control is optional, and disappears on click.
        if "galleryLoadingDeadline]).then" not in html:
            raise RuntimeError("Missing bounded loading shell")
        (dest/"index.html").write_text(html)
    files={p.name:p.stat().st_size for p in dest.iterdir()}
    (dest/"build-manifest.json").write_text(json.dumps(dict(godot=version,files=files,source_allowlist=sources),indent=2))
    print(files)


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output",type=Path)
    parser.add_argument("--gallery-runtime",type=Path)
    parser.add_argument("--neighbors",action="store_true",help="Build playable arena with two neighbours")
    args=parser.parse_args()
    build(args.output.resolve(),args.gallery_runtime,args.neighbors)
