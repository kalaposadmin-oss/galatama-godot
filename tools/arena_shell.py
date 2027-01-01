"""Bind the Godot arena pack to its HTML so cached revisions cannot mix."""
from base64 import b64encode
from pathlib import Path


def bundle_arena(shell, dest):
    pack = dest / "index.pck"
    payload = pack.read_bytes()
    if not payload.startswith(b"GDPC") or f'"index.pck":{len(payload)}' not in shell:
        raise ValueError("invalid Godot arena pack or size")
    marker = '<script src="index.js"></script>'
    data = b64encode(payload).decode("ascii")
    boot = Path(__file__).with_name("arena_boot.js").read_text()
    shell = shell.replace(marker, f'<script type="application/octet-stream" id="arena-data">{data}</script>\n<script>{boot}</script>\n'+marker)
    shell = shell.replace('const engine = new Engine', 'GODOT_CONFIG.persistentPaths = [];\nconst engine = new Engine')
    shell = shell.replace('<progress id="status-progress"', '<div id="arena-stage" style="position:absolute;bottom:14%;width:100%;text-align:center;color:white;font:16px sans-serif">Memuat arena…</div><progress id="status-progress"')
    start = shell.index("Promise.race([engine.startGame({")
    end = shell.index("}), galleryLoadingDeadline]", start)
    shell = shell[:start] + "Promise.race([startArena(), galleryLoadingDeadline]" + shell[end+len("}), galleryLoadingDeadline]"):]
    shell = shell.replace('return new Response(bytes,', 'document.getElementById("arena-stage").textContent = "Menjalankan engine Godot…";\n  return new Response(bytes,')
    shell = shell.replace('setStatusMode(\'notice\');', '''setStatusMode('notice');
        const retry = document.createElement("button");
        retry.textContent = "Muat ulang arena";
        retry.style.cssText = "display:block;margin:14px auto;padding:12px";
        retry.onclick = () => location.reload();
        statusNotice.appendChild(retry);''')
    if 'id="arena-data"' not in shell or 'persistentPaths = []' not in shell:
        raise ValueError("unexpected Godot shell")
    pack.unlink()
    return shell
