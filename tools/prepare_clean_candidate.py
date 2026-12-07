"""Extrae un commit exacto sin cachés y prepara solo las plantillas fijadas."""
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import zipfile

root = Path(__file__).resolve().parent.parent
revision = subprocess.check_output(['git', 'rev-parse', sys.argv[1] if len(sys.argv)>1 else 'HEAD'], cwd=root).decode().strip()
if not re.fullmatch(r'[a-f0-9]{40}', revision): raise SystemExit('Commit no válido.')
base = root / '.tools'
base.mkdir(exist_ok=True)
destination = base / ('e14_clean_' + revision[:12])
if destination.exists(): raise SystemExit('La copia ya existe; no se sobrescribe.')
archive = base / ('e14_source_' + revision[:12] + '.zip')
subprocess.run(['git', 'archive', '--format=zip', '--output', str(archive), revision], cwd=root, check=True)
destination.mkdir()
with zipfile.ZipFile(archive) as source:
    for item in source.infolist():
        if not (destination / item.filename).resolve().is_relative_to(destination.resolve()): raise SystemExit('Ruta de archivo fuera de la copia.')
    source.extractall(destination)
assert not any((destination / folder).exists() for folder in ['.git', '.godot', '.tools', 'entregas'])
versions = json.loads((destination / 'tool_versions.json').read_text(encoding='utf-8-sig'))
templates = root / '.tools/templates'
assert (templates / 'version.txt').read_text(encoding='utf-8-sig').strip() == versions['export_templates_verified_version']
target = destination / '.tools/templates'
target.mkdir(parents=True)
hashes = {}
for filename in ['windows_debug_x86_64.exe', 'windows_release_x86_64.exe', 'version.txt']:
    shutil.copyfile(templates / filename, target / filename)
    hashes[filename] = hashlib.sha256((target / filename).read_bytes()).hexdigest()
manifest = {'source_commit': revision, 'source_archive_sha256': hashlib.sha256(archive.read_bytes()).hexdigest(), 'clean_path': str(destination), 'initial_cache_absent': True, 'initial_profiles_absent': True, 'only_external_inputs': ['Godot executable fixed by tool_versions.json', 'matching export templates copied byte-for-byte', 'Python standard library'], 'godot_sha256': hashlib.sha256(Path(versions['godot_executable']).read_bytes()).hexdigest(), 'template_sha256': hashes}
(base / 'e14_clean_manifest.json').write_text(json.dumps(manifest, indent=2)+'\n', encoding='utf-8', newline='\n')
print(json.dumps(manifest), flush=True)
