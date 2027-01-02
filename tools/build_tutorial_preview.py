"""Build an isolated school review with a matching trusted Godot 4.8 Web runtime.
No deployment and no changes to the source project. Browser-local userfs stays enabled.
"""
import argparse
import gzip
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]

# This preview reuses the known single-thread Godot Web runtime shell, so it
# must carry the mobile entry control itself instead of relying on the source
# project's export preset being present in that shell.
FULLSCREEN_SHELL = r'''<style>
#galatama-full{position:fixed;left:50%;bottom:calc(18px + env(safe-area-inset-bottom,0px));transform:translateX(-50%);z-index:10000;border:1px solid #b4c7ad;border-radius:10px;background:#163d31;color:#fff;padding:11px 18px;font:700 15px system-ui,sans-serif;letter-spacing:.02em;touch-action:manipulation;box-shadow:0 2px 12px #0008}
#galatama-rotate{position:fixed;inset:0;z-index:9999;background:#102820;color:#fff;display:none;place-items:center;text-align:center;font:700 18px system-ui,sans-serif;pointer-events:none;padding:24px}
@media (orientation:portrait) and (pointer:coarse){#galatama-rotate{display:grid}}
</style><script>
(function(){
function install(){
 if(!window.matchMedia||!matchMedia('(pointer: coarse)').matches)return;
 if(document.getElementById('galatama-full'))return;
 const b=document.createElement('button');b.id='galatama-full';b.type='button';b.textContent='MASUK FULLSCREEN';
 const p=document.createElement('div');p.id='galatama-rotate';p.textContent='GALATAMA — putar HP ke posisi landscape';
 document.body.append(b,p);
 const sync=()=>{const active=!!document.fullscreenElement;b.style.display=active?'none':'block';b.textContent='MASUK FULLSCREEN';};
 b.addEventListener('click',async()=>{
  b.disabled=true;
  try{
   await document.documentElement.requestFullscreen();
   try{if(screen.orientation&&screen.orientation.lock)await screen.orientation.lock('landscape')}catch(e){}
  }catch(e){b.textContent='COBA FULLSCREEN LAGI';b.style.display='block'}
  finally{b.disabled=false;sync()}
 });
 document.addEventListener('fullscreenchange',sync);
 sync();
}
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',install,{once:true});else install();
})();
</script>'''


def build(dest: Path, runtime: Path):
    version = subprocess.check_output(['godot', '--version'], text=True).strip()
    original = json.loads((runtime / 'build-manifest.json').read_text())
    if not version.startswith('4.8.') or original['godot'] != version:
        raise RuntimeError('Godot runtime version mismatch')
    dest.mkdir(parents=True, exist_ok=True)
    if any(dest.iterdir()):
        raise RuntimeError('Output must be empty')
    sources = ['project.godot', 'export_presets.cfg', 'scenes/main_menu.tscn', 'scenes/training.tscn']
    sources += ['scripts/' + n + '.gd' for n in ('main_menu', 'main_menu_hud', 'training', 'fishing_sim', 'fish_profiles', 'fish_model', 'fishing_hud')]
    sources += [str(p.relative_to(ROOT)) for folder in ('resources/tutorial', 'systems/tutorial', 'scenes/tutorial', 'ui/tutorial') for p in (ROOT / folder).rglob('*') if p.is_file()]
    sources += ['scripts/arena/study/' + n + '.gd' for n in ('angler','portrait','outfit','grip','surface')]
    sources += ['scripts/assets/' + n + '.gd' for n in ('fishing_tackle_factory','fishing_tackle_detail_factory')]
    sources += ['shaders/' + n + '.gdshader' for n in ('bank', 'pond', 'fish','angler_study')]
    sources += ['assets/' + n + suffix for n in ('arena_atlas.webp', 'bima_atlas.webp', 'shore.png', 'nila.png', 'lele.webp', 'bawal.webp', 'Inter-Regular.ttf', 'Inter-Bold.ttf', 'Montserrat-BoldItalic.ttf') for suffix in ('', '.import')]
    sources += ['assets/INTER_OFL.txt', 'assets/MONTSERRAT_OFL.txt']
    with tempfile.TemporaryDirectory(prefix='galatama-school-') as tmp:
        project = Path(tmp)
        for rel in sources:
            (project / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / rel, project / rel)
        preset = project / 'export_presets.cfg'
        cfg = preset.read_text().replace('progressive_web_app/enabled=true', 'progressive_web_app/enabled=false').replace('include_filter=""', 'include_filter="assets/*OFL.txt"')
        preset.write_text(cfg)
        for asset, limit in (('shore.png',1536),('nila.png',1280),('lele.webp',1280),('bawal.webp',1280)):
            imp = project / 'assets' / (asset+'.import')
            imp.write_text(re.sub(r'process/size_limit=\d+', f'process/size_limit={limit}', imp.read_text()))
        for cmd in (['--editor','--import','--quit'], ['--export-pack','Web',str(dest/'index.pck')]):
            r = subprocess.run(['godot','--headless','--path',str(project),*cmd], text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180)
            print(r.stdout)
            if r.returncode or re.search(r'SCRIPT ERROR|Parse Error|^ERROR:',r.stdout,re.M):
                raise RuntimeError('Godot build failed')
    # The source tests are not enough: run actual navigation/checkpoints from
    # the binary exported resources, not from the editor project directory.
    for test in ('check_tutorial_foundation.gd', 'check_tutorial_route.gd', 'check_tutorial_web_storage.gd', 'check_guided_lesson.gd', 'check_nila_challenge.gd', 'check_visual_pacing.gd'):
        with tempfile.TemporaryDirectory(prefix='galatama-pack-test-') as tmp:
            env = dict(os.environ, XDG_DATA_HOME=str(Path(tmp) / 'data'))
            r = subprocess.run(['godot','--headless','--main-pack',str(dest/'index.pck'),
                                '--script',str(ROOT/'tests'/test)],
                               cwd=tmp, env=env, text=True, stdout=subprocess.PIPE,
                               stderr=subprocess.STDOUT, timeout=90)
            print(r.stdout)
            if r.returncode or re.search(r'SCRIPT ERROR|Parse Error|^ERROR:',r.stdout,re.M):
                raise RuntimeError('Exported pack regression: '+test)
    for name in ('index.js','index.wasm.bin','index.audio.position.worklet.js','index.audio.worklet.js','index.icon.png','index.apple-touch-icon.png','index.png'):
        if (runtime/name).stat().st_size != original['files'][name]:
            raise RuntimeError('Runtime file mismatch: '+name)
        shutil.copyfile(runtime/name,dest/name)
    html = (runtime/'index.html').read_text()
    raw = gzip.decompress((dest/'index.wasm.bin').read_bytes())
    if not raw.startswith(b'\0asm') or f'"index.wasm":{len(raw)}' not in html or 'GODOT_THREADS_ENABLED = false' not in html:
        raise RuntimeError('Unexpected runtime')
    # Preserve the gallery's bounded loader but enable persistent browser user data.
    html = html.replace('Galeri Ikan','Sekolah Memancing').replace('Galeri belum siap','Sekolah belum siap')
    if '</head>' not in html:
        raise RuntimeError('Godot Web runtime has no closing head tag')
    html = html.replace('</head>', FULLSCREEN_SHELL + '</head>', 1)
    html = re.sub(r'"index.pck":\d+', f'"index.pck":{(dest/"index.pck").stat().st_size}', html)
    html = re.sub(r'GODOT_CONFIG\.persistentPaths\s*=\s*\[\];','',html)
    if 'galleryLoadingDeadline]).then' not in html: raise RuntimeError('Missing bounded loader')
    if 'MASUK FULLSCREEN' not in html or 'document.fullscreenElement' not in html:
        raise RuntimeError('Missing robust mobile fullscreen control')
    (dest/'index.html').write_text(html)
    # Keep notices accessible even on static hosts.
    for name in ('INTER_OFL.txt','MONTSERRAT_OFL.txt'):
        shutil.copyfile(ROOT/'assets'/name,dest/name)
    pack=(dest/'index.pck').read_bytes()
    if not pack.startswith(b'GDPC') or not all(s in pack for s in (b'school_menu',b'nila_practice',b'nila_intro',b'nila_cast_demo',b'nila_guided',b'fishing_sim')) or b'arena_showcase' in pack:
        raise RuntimeError('Unexpected PCK contents')
    files={p.name:p.stat().st_size for p in dest.iterdir()}
    (dest/'build-manifest.json').write_text(json.dumps({'godot':version,'files':files,'source_allowlist':sources},indent=2))
    print(files)


if __name__ == '__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=Path)
    parser.add_argument('--gallery-runtime',type=Path,required=True)
    args=parser.parse_args()
    build(args.output.resolve(),args.gallery_runtime.resolve())
