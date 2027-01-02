"""Build only the single-angler review scene. No change to project.godot or gameplay."""
from pathlib import Path
import argparse
import gzip
import json
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SCENE = "scenes/assets/angler_showcase.tscn"
SOURCES = [SCENE, "scenes/assets/angler_study.tscn", "assets/arena_atlas.webp",
           "assets/arena_atlas.webp.import", "shaders/angler_study.gdshader"]
SOURCES += sorted(p.relative_to(ROOT).as_posix() for p in (ROOT / "scripts/arena/study").glob("*.gd"))


def add_review(dest, proofs):
    """Optional recorded version for browsers without WebGL2. No media downloaded in 3D."""
    for name in ("motion.mp4", "0000.png", "face.jpg", "reel.jpg", "net.jpg"):
        shutil.copyfile(proofs / name, dest / name)
    shutil.copyfile(ROOT / "tools/angler_review.html", dest / "review.html")
    path = dest / "index.html"
    html = path.read_text()
    start = "function displayFailureNotice(err) {"
    if start not in html or "review.html#webgl2" in html:
        raise RuntimeError("Cannot install proof on this shell")
    html = html.replace(start, start + """
        const issue = String(err).includes("WebGL2") ? "review.html#webgl2" : "review.html#load";
        location.replace(issue);""")
    html = html.replace('<div id="status">','''<div id="status">
        <a href="review.html" style="position:absolute;bottom:2%;z-index:3;color:#ffda82;font:16px system-ui;padding:8px">Lihat rekaman gerakan</a>''')
    path.write_text(html)
    manifest = dest / "build-manifest.json"
    meta = json.loads(manifest.read_text())
    meta["files"] = {p.name:p.stat().st_size for p in dest.iterdir() if p!=manifest}
    manifest.write_text(json.dumps(meta, indent=2))


def build(dest, runtime=None):
    version = subprocess.check_output(["godot", "--version"], text=True).strip()
    if not version.startswith("4.8."):
        raise RuntimeError("Expected Godot 4.8")
    dest.mkdir(parents=True, exist_ok=True)
    if any(dest.iterdir()):
        raise RuntimeError("Choose an empty output directory")
    with tempfile.TemporaryDirectory(prefix="angler-") as temp:
        tmp = Path(temp)
        for source in SOURCES:
            (tmp / source).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / source, tmp / source)
        cfg = re.sub(r'config/name=.*', 'config/name="GALATAMA — Studi Pemancing"',
                     (ROOT / "project.godot").read_text())
        cfg = re.sub(r'run/main_scene=.*', f'run/main_scene="res://{SCENE}"', cfg)
        cfg = cfg.replace("emulate_mouse_from_touch=false", "emulate_mouse_from_touch=true")
        (tmp / "project.godot").write_text(cfg)
        preset = re.sub(r'html/head_include=.*', 'html/head_include=""', (ROOT / "export_presets.cfg").read_text())
        (tmp / "export_presets.cfg").write_text(preset.replace("progressive_web_app/enabled=true",
                                                              "progressive_web_app/enabled=false"))
        # Downscale only the copy. Avoid automatic VRAM reimport in the GL build.
        imp = tmp / "assets/arena_atlas.webp.import"
        imp.write_text(imp.read_text().replace("process/size_limit=0", "process/size_limit=1024"))
        def run(*args):
            result = subprocess.run(["godot", "--headless", "--path", str(tmp), *args],
                                    text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=180)
            print(result.stdout)
            if result.returncode or re.search(r"SCRIPT ERROR|Parse Error|^ERROR:", result.stdout, re.M):
                raise RuntimeError(f"Godot failed: {args}")
        run("--editor", "--import", "--quit")
        run("--script", str(ROOT / "tests/check_angler_study.gd"))
        run("--quit-after", "30")
        if runtime:
            # Reuse only the unthreaded shell and engine of our own matching gallery build.
            manifest = json.loads((runtime / "build-manifest.json").read_text())
            if manifest["godot"] != version:
                raise RuntimeError("Engine version mismatch")
            run("--export-pack", "Web", str(dest / "index.pck"))
            for filename in ("index.js", "index.wasm.bin", "index.audio.position.worklet.js",
                             "index.audio.worklet.js", "index.icon.png", "index.apple-touch-icon.png", "index.png"):
                if manifest["files"][filename] != (runtime / filename).stat().st_size:
                    raise RuntimeError(f"Runtime size mismatch: {filename}")
                shutil.copyfile(runtime / filename, dest / filename)
            raw = gzip.decompress((dest / "index.wasm.bin").read_bytes())
            html = (runtime / "index.html").read_text()
            if not raw.startswith(b"\0asm") or f'"index.wasm":{len(raw)}' not in html or "GODOT_THREADS_ENABLED = false" not in html:
                raise RuntimeError("Unexpected Web runtime")
            html = html.replace("Galeri Ikan", "Studi Pemancing").replace("Galeri belum siap", "Model belum siap")
        else:
            run("--export-release", "Web", str(dest / "index.html"))
            raw = (dest / "index.wasm").read_bytes()
            (dest / "index.wasm.bin").write_bytes(gzip.compress(raw, mtime=0))
            (dest / "index.wasm").unlink()
            loader = (ROOT / "tools/gallery_web_loader.js").read_text().replace("__WASM_BYTES__", str(len(raw)))
            loader = loader.replace("Galeri belum siap", "Model belum siap")
            html = (dest / "index.html").read_text().replace('<script src="index.js">', '<script>'+loader+'</script><script src="index.js">')
            html = html.replace("engine.startGame({", "Promise.race([engine.startGame({").replace(
                "}).then(() => {\n\t\t\tsetStatusMode('hidden');", "}), galleryLoadingDeadline]).then(() => {\n\t\t\tclearTimeout(galleryLoadingTimer);\n\t\t\tsetStatusMode('hidden');")
        pck = (dest / "index.pck").read_bytes()
        if not pck.startswith(b"GDPC") or b"angler_showcase" not in pck or b"fishing_sim" in pck:
            raise RuntimeError("Unexpected PCK contents")
        html = re.sub(r'"index.pck":\d+', f'"index.pck":{len(pck)}', html)
        html = html.replace("const engine = new Engine", "GODOT_CONFIG.persistentPaths = [];\nconst engine = new Engine")
        if 'galleryLoadingDeadline]).then' not in html or f'"index.pck":{len(pck)}' not in html:
            raise RuntimeError("Unknown Godot shell format")
        (dest / "index.html").write_text(html)
    files = {p.name: p.stat().st_size for p in dest.iterdir()}
    (dest / "build-manifest.json").write_text(json.dumps(dict(godot=version, files=files, source_allowlist=SOURCES), indent=2))
    print(files)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--gallery-runtime", type=Path, help="Optional trusted matching gallery dist directory")
    parser.add_argument("--proofs", type=Path, help="Directory of offline model renders")
    args = parser.parse_args()
    build(args.output.resolve(), args.gallery_runtime)
    if args.proofs:
        add_review(args.output.resolve(), args.proofs)
