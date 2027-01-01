#!/usr/bin/env python3
"""Isolated Godot showcase exports; never modifies full project or gameplay."""
import argparse
import gzip
import json
import pathlib
import re
import shutil
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
FILES = [
    "scenes/assets/fish_species_showcase.tscn",
    "scripts/assets/fish_species_actor.gd",
    "scripts/assets/fish_species_factory.gd",
    "scripts/assets/fish_species_showcase.gd",
    "shaders/species_preview.gdshader",
    "assets/nila.png", "assets/lele.webp", "assets/bawal.webp",
]

ARENA_FILES = [
    "scenes/assets/arena_showcase.tscn",
    "scripts/arena/angler_activity.gd",
    "scripts/arena/arena_anglers.gd",
    "scripts/arena/arena_world.gd",
    "scripts/arena/arena_showcase.gd",
    "shaders/arena_water.gdshader", "shaders/arena_stone.gdshader",
    "scripts/arena/angler_mesh.gd", "assets/arena_atlas.webp", "assets/arena_bank.webp",
]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=pathlib.Path, help="New empty export directory")
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--target", choices=["gallery", "arena"], default="gallery")
    args = parser.parse_args()
    arena = args.target == "arena"
    allowlist = ARENA_FILES if arena else FILES
    scene = "scenes/assets/arena_showcase.tscn" if arena else "scenes/assets/fish_species_showcase.tscn"
    title = "Arena 30 Lapak" if arena else "Galeri Ikan"
    dest = args.output.resolve()
    dest.mkdir(parents=True, exist_ok=True)
    if any(dest.iterdir()):
        parser.error("Export directory must be empty")
    version = subprocess.check_output([args.godot, "--version"], text=True)
    if not version.startswith("4.8."):
        parser.error("Godot 4.8 required")
    with tempfile.TemporaryDirectory(prefix="galatama-gallery-") as tmp:
        project = pathlib.Path(tmp)
        for rel in allowlist:
            target = project / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / rel, target)
            if arena and rel.endswith(".webp"):
                shutil.copyfile(ROOT / (rel + ".import"), project / (rel + ".import"))
        if not arena:
            (project / "tools").mkdir()
            shutil.copyfile(ROOT / "tools/bake_gallery_meshes.gd.txt", project / "tools/bake_gallery_meshes.gd")
        config = (ROOT / "project.godot").read_text()
        config = re.sub(r'config/name=.*', f'config/name="GALATAMA — {title}"', config)
        config = re.sub(r'run/main_scene=.*', f'run/main_scene="res://{scene}"', config)
        config = config.replace("pointing/emulate_mouse_from_touch=false", "pointing/emulate_mouse_from_touch=true")
        (project / "project.godot").write_text(config)
        preset = (ROOT / "export_presets.cfg").read_text()
        preset = re.sub(r'html/head_include=.*', 'html/head_include=""', preset)
        preset = preset.replace("progressive_web_app/enabled=true", "progressive_web_app/enabled=false")
        preset = preset.replace('exclude_filter="docs/*,tests/*"', 'exclude_filter="tools/*"')
        (project / "export_presets.cfg").write_text(preset)

        def run(*opts):
            result = subprocess.run([args.godot, "--headless", "--path", str(project), *opts],
                                    text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=180)
            print(result.stdout, end="")
            if result.returncode or re.search(r'(SCRIPT ERROR|Parse Error|^ERROR:)', result.stdout, re.M):
                raise RuntimeError("Godot command failed: " + " ".join(opts))

        run("--editor", "--import", "--quit")
        if arena:
            shutil.copyfile(ROOT / "tests/check_arena.gd", project / "check_arena.gd")
            run("--script", "check_arena.gd")
            (project / "check_arena.gd").unlink()
            (project / "check_arena.gd.uid").unlink(missing_ok=True)
        else:
            # Import-only downscaling + lossy encoding; original artwork untouched.
            for rel in FILES[-3:]:
                imp = project / (rel + ".import")
                cfg = imp.read_text()
                for key, value in {"compress/mode": "1", "compress/lossy_quality": "0.84",
                                   "process/size_limit": "1280", "mipmaps/generate": "true",
                                   "detect_3d/compress_to": "0"}.items():
                    cfg = re.sub(r"(?m)^" + re.escape(key) + r"=.*", key+"="+value, cfg)
                imp.write_text(cfg)
            shutil.rmtree(project / ".godot")
            run("--editor", "--import", "--quit")
            run("--script", "tools/bake_gallery_meshes.gd")
            run("--editor", "--import", "--quit")
            # Same regression suite, but allow the deliberately downscaled textures.
            test = (ROOT / "tests/check_fish_species.gd").read_text().replace(
                "skin.get_width() >= 1400", "skin.get_width() >= 1000 and skin.get_width() <= 1280")
            (project / "check_gallery.gd").write_text(test)
            run("--script", "check_gallery.gd")
            (project / "check_gallery.gd").unlink()
            (project / "check_gallery.gd.uid").unlink(missing_ok=True)
        run("--quit-after", "50", scene)
        run("--export-release", "Web", str(dest / "index.html"))

    # Site hosting requires files below its per-file cap. Serve the same WASM
    # via an explicit gzip payload, with validation and finite error handling.
    wasm = dest / "index.wasm"
    raw = wasm.read_bytes()
    (dest / "index.wasm.bin").write_bytes(gzip.compress(raw, compresslevel=9, mtime=0))
    wasm.unlink()
    html = dest / "index.html"
    shell = html.read_text()
    loader = (ROOT / "tools/gallery_web_loader.js").read_text().replace("__WASM_BYTES__", str(len(raw)))
    if arena:
        loader = loader.replace("Galeri belum siap", "Arena belum siap")
    shell = shell.replace('<script src="index.js"></script>', '<script>\n'+loader+'\n</script>\n<script src="index.js"></script>')
    if loader not in shell:
        raise RuntimeError("Godot loader shell changed")
    shell = shell.replace("engine.startGame({", "Promise.race([engine.startGame({")
    shell = shell.replace("}).then(() => {\n\t\t\tsetStatusMode('hidden');", "}), galleryLoadingDeadline]).then(() => {\n\t\t\tclearTimeout(galleryLoadingTimer);\n\t\t\tsetStatusMode('hidden');")
    shell = shell.replace("console.error(err);", "clearTimeout(galleryLoadingTimer);\n\t\tconsole.error(err);")
    if "}), galleryLoadingDeadline]" not in shell:
        raise RuntimeError("Godot start shell changed")
    if arena:
        from arena_shell import bundle_arena
        shell = bundle_arena(shell, dest)
    html.write_text(shell)
    files = {p.name:p.stat().st_size for p in dest.iterdir() if p.is_file()}
    (dest / "build-manifest.json").write_text(json.dumps({"godot": version.strip(), "files":files,
         "source_allowlist": allowlist}, indent=2)+"\n")
    print(json.dumps(files, indent=2))

if __name__ == "__main__":
    main()
