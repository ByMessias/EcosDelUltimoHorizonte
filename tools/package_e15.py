"""Empaqueta el RC1 validado y sus fuentes, sin exportar ni publicar."""
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import zipfile
from datetime import datetime

ROOT = Path(__file__).resolve().parent.parent
SOURCE = 'bce047153eee57c1efa512d64af2bb13dcb1cfbd'
VERSION = '0.8.0-rc1'
SECRET = re.compile(rb'gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY')

def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()

def record(path):
    return {'bytes': path.stat().st_size, 'sha256': sha(path)}

def write(path, text):
    path.write_text(text.rstrip()+'\n', encoding='utf-8', newline='\n')

def dump(path, data):
    write(path, json.dumps(data, ensure_ascii=False, indent=2))

def safe_member(name):
    path = PurePosixPath(name)
    if path.is_absolute() or '..' in path.parts or '\\' in name or ':' in name:
        raise RuntimeError('Ruta ZIP no válida: '+name)
    if any(part.lower() in {'.git', '.godot', '.tools', '__pycache__', 'entregas'} for part in path.parts):
        raise RuntimeError('Directorio privado/caché en ZIP: '+name)
    if path.name.lower() in {'.env', 'export_credentials.cfg'} or path.name.startswith('.env.') and path.name != '.env.example':
        raise RuntimeError('Configuración privada en ZIP: '+name)
    if path.suffix.lower() in {'.p12', '.pfx', '.key', '.pyc'}:
        raise RuntimeError('Archivo privado/innecesario en ZIP: '+name)

def validate_zip(path):
    with zipfile.ZipFile(path) as archive:
        if archive.testzip() is not None:
            raise RuntimeError('CRC incorrecto: '+str(path))
        if len(archive.namelist()) != len(set(archive.namelist())):
            raise RuntimeError('Entradas duplicadas: '+str(path))
        for item in archive.infolist():
            safe_member(item.filename)
            if not item.is_dir() and PurePosixPath(item.filename).suffix.lower() in {'.gd','.cfg','.json','.txt','.md','.py','.ps1','.cmd','.godot'}:
                if SECRET.search(archive.read(item)):
                    raise RuntimeError('Posible secreto en '+item.filename)

def main():
    current = subprocess.check_output(['git','rev-parse','HEAD'], cwd=ROOT, text=True).strip()
    dirty = subprocess.check_output(['git','status','--porcelain','--untracked-files=no'], cwd=ROOT, text=True)
    if dirty.strip():
        raise SystemExit('Registra los cambios de entrega antes de empaquetar; no se oculta una fuente modificada.')
    run = datetime.now().strftime('%Y%m%d_%H%M%S')
    output = ROOT/'entregas'/('E15_'+VERSION+'_'+run)
    output.mkdir(parents=True, exist_ok=False)
    work = ROOT/'.tools'/('e15_'+run)
    game = work/'Ecos-del-Ultimo-Horizonte'
    game.mkdir(parents=True, exist_ok=False)
    e14 = json.loads((ROOT/'docs/evidencias/E14_release.json').read_text(encoding='utf-8'))
    e13 = json.loads((ROOT/'docs/evidencias/E13_release.json').read_text(encoding='utf-8'))
    for ext in ('exe','pck'):
        original = ROOT/f'entregas/Ecos-RC1.{ext}'
        expected = next(a for a in e14['artifacts'] if a['path'].endswith('Ecos-RC1.'+ext))
        if record(original) != {k:expected[k] for k in ('bytes','sha256')}:
            raise RuntimeError('El binario ya no coincide con el candidato E14: '+ext)
        shutil.copy2(original, game/f'Ecos-del-Ultimo-Horizonte.{ext}')
    docs = output/'Documentacion'
    docs.mkdir()
    copies = {
        'docs/CREDITOS_CONTENIDO.md':'CREDITOS.txt',
        'docs/LICENCIAS_GODOT.json':'LICENCIAS_GODOT.json',
        'docs/E15_ENTREGA.md':'GUIA_E15.md',
        'docs/E15_DISTRIBUCION_BORRADOR.md':'DISTRIBUCION_BORRADOR.md',
        'docs/evidencias/E15_REVISION_EQUIPO.txt':'REVISION_EQUIPO.txt',
        'docs/evidencias/E14_INFORME.md':'PRUEBAS_E14.md',
        'docs/evidencias/E14_QA.md':'QA_E14.md',
        'docs/evidencias/E14_performance.json':'RENDIMIENTO_E14.json',
        'docs/evidencias/E14_reconstruccion.json':'RECONSTRUCCION_E14.json',
    }
    for source, target in copies.items(): shutil.copy2(ROOT/source, docs/target)
    write(docs/'RECONSTRUIR.txt', '''RECONSTRUIR EL JUEGO 0.8.0-rc1
1. Extraer Ecos-Fuentes-0.8.0-rc1-bce0471.zip en una carpeta nueva.
2. Fuente exacta: bce047153eee57c1efa512d64af2bb13dcb1cfbd. Los estados
   históricos del ZIP pertenecen a ese commit. Esta documentación E15 es posterior.
3. Instalar Godot estándar 4.7.2, Python y PowerShell. GUT 9.7.1 ya está incluido.
   No actualizar versiones. Revisar tool_versions.json; adaptar SOLO la ruta
   godot_executable a la instalación local y registrar esa adaptación.
4. Preparar las plantillas oficiales de 4.7.2 usando tools/prepare-templates.ps1
   -Archive RUTA_TPZ -Checksums RUTA_SHA512. No se incluyen motor ni plantillas.
   Documentación de configuración en docs/HERRAMIENTAS_Y_CONFIGURACION.md.
5. Ejecutar ./tools/verify_e14.ps1 -Export -Render -Walkthrough desde la raíz.
   Genera entregas/Ecos-RC1.exe y Ecos-RC1.pck. Mantener ambos juntos.
6. Los recursos normalizados necesarios ya están incluidos; no regenerar arte.
   Las utilidades históricas pueden requerir el prototipo original del equipo.
7. Comparar resultados con PRUEBAS_E14.md. Una reconstrucción funcional no
   garantiza identidad binaria entre dos equipos si no se comparan sus hashes.
Para volver a generar el paquete E15, usar tools/package_e15.py desde el
repositorio main con sus archivos de entrega y binarios validados presentes.
El ZIP de fuente exacta del juego no incluye herramientas E15 posteriores.
''')
    write(docs/'INSTALAR_Y_REVERTIR.txt', '''JUGAR Y CONSERVAR DATOS
Extraer el ZIP Windows completo. Abrir Ecos-del-Ultimo-Horizonte.exe y
conservar el PCK en la misma carpeta. No requiere editor ni instalación.
La versión visible sigue siendo 0.8.0-rc1: no se cambió el juego en E15.
Usar Continuar para la partida existente. Nueva partida pide confirmación.
El lanzador Probar-sin-cambiar-partida.cmd usa un perfil nuevo cada vez.
No sirve para comprobar persistencia entre dos arranques.

Datos normales: %APPDATA%/Godot/app_userdata/Ecos del Último Horizonte/
Campaña: campaign_e06_debug.json; opciones en archivos separados.
Antes de sustituir versiones o restaurar una copia, cerrar el juego y copiar
TODA la carpeta de datos a una ubicación elegida por el usuario. No borrarla.

REVERSIÓN
Se conserva Reversion-0.7.1-Pruebas-Windows.zip con su hash registrado.
Extraerlo en OTRA carpeta; no mezclar EXE y PCK de versiones diferentes.
Arrancar primero su lanzador aislado para comprobar funcionamiento.
No se garantiza cargar en una versión anterior un guardado posterior sin
probarlo: usar una copia previa compatible si se necesita restaurar progreso.
Restaurar datos es una decisión humana; estos paquetes no borran partidas.

Verificar ZIP: Get-FileHash -Algorithm SHA256 RUTA_ZIP
Comparar con SHA256SUMS.txt. El hash de ENTREGA_COMPLETA.zip está en
SHA256_ENTREGA_COMPLETA.txt, fuera del ZIP para evitar una huella circular.
''')
    write(docs/'PENDIENTES.txt', '''PENDIENTES DE REVISIÓN E15
No hay críticas o altas identificadas en las comprobaciones técnicas E14.
Eso no demuestra ausencia total de errores ni aceptación humana final.
- Tres revisiones del equipo: pendientes; rellenar REVISION_EQUIPO.txt.
- Partida humana completa, orientación, velocidad, dificultad y mezcla.
- Mando físico y segundo ordenador: no disponibles, no probados.
- Detalles visuales indicados anteriormente: pendientes de caracterizar.
- Nombres confirmados: Madelin Paulino, Jesús Taveras y Oliver Nuñez.
  Funciones individuales, autoría y permisos del arte: por documentar.
- El menú interno conserva créditos RC1; CREDITOS.txt incorpora los nombres.
- Banco de mejoras propuesto: pospuesto, no implementado. No hay moneda nueva.
- Duración humana y requisitos mínimos: no medidos.
- No hay publicación nueva ni conversión automática a versión final.
''')
    for filename in ('CREDITOS.txt','LICENCIAS_GODOT.json','REVISION_EQUIPO.txt','PENDIENTES.txt','INSTALAR_Y_REVERTIR.txt'):
        shutil.copy2(docs/filename, game/filename)
    e14_archive = next(a for a in e14['artifacts'] if a['path'].endswith('.zip'))
    e14_path = ROOT/e14_archive['path']
    if sha(e14_path) != e14_archive['sha256']: raise RuntimeError('ZIP original E14 diferente.')
    with zipfile.ZipFile(e14_path) as archive:
        old_readme = archive.read('Ecos-del-Ultimo-Horizonte/LEEME.txt').decode('utf-8')
        build = json.loads(archive.read('Ecos-del-Ultimo-Horizonte/BUILDINFO.json'))
    old_readme = old_readme.replace('Candidato E14 para revisión. E15 no iniciada.', 'Paquete E15 para revisión final del equipo. Juego RC1 sin cambios.').replace('FORMULARIO.txt','REVISION_EQUIPO.txt')
    old_readme = old_readme.replace('Los nombres y permisos del arte','Las funciones individuales y permisos del arte')
    write(game/'LEEME.txt', old_readme)
    write(game/'Probar-sin-cambiar-partida.cmd','@echo off\n"%~dp0Ecos-del-Ultimo-Horizonte.exe" -- --menu-review')
    build.update({'packaging_commit':current,'status':'E15 preparado, revisión humana pendiente; RC1 sin cambios'})
    dump(game/'BUILDINFO.json', build)
    game_zip = output/'Ecos-0.8.0-rc1-Windows-E15.zip'
    with zipfile.ZipFile(game_zip,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
        for path in sorted(game.iterdir()): archive.write(path, game.name+'/'+path.name)
    source_zip = output/'Ecos-Fuentes-0.8.0-rc1-bce0471.zip'
    subprocess.run(['git','archive','--format=zip','--output',str(source_zip),SOURCE],cwd=ROOT,check=True)
    reconstruction = json.loads((ROOT/'docs/evidencias/E14_reconstruccion.json').read_text())
    if sha(source_zip) != reconstruction['source_archive_sha256']:
        raise RuntimeError('Archivo fuente diferente al validado en E14.')
    # Comparar todos los archivos archivados con Git; el sello E14 cubre solo runtime.
    with zipfile.ZipFile(source_zip) as archive:
        members = [i for i in archive.infolist() if not i.is_dir()]
        batch = subprocess.Popen(['git','cat-file','--batch'],cwd=ROOT,stdin=subprocess.PIPE,stdout=subprocess.PIPE)
        try:
            for item in members:
                batch.stdin.write((SOURCE+':'+item.filename+'\n').encode()); batch.stdin.flush()
                header=batch.stdout.readline().split()
                if len(header)!=3 or header[1]!=b'blob': raise RuntimeError('Blob ausente: '+item.filename)
                content=batch.stdout.read(int(header[2])); batch.stdout.read(1)
                if content != archive.read(item): raise RuntimeError('Contenido fuente diferente: '+item.filename)
        finally:
            batch.stdin.close(); batch.wait()
    previous = next(a for a in e13['artifacts'] if a['path'].endswith('.zip'))
    previous_path = ROOT/previous['path']
    if sha(previous_path)!=previous['sha256']: raise RuntimeError('Reversión diferente a E13.')
    reversal = output/'Reversion-0.7.1-Pruebas-Windows.zip'
    shutil.copy2(previous_path, reversal)
    for path in (game_zip,source_zip,reversal): validate_zip(path)
    extracted = work/'Extraido'
    with zipfile.ZipFile(game_zip) as archive: archive.extractall(extracted)
    inner = {p.name:record(p) for p in game.iterdir()}
    for name, expected in inner.items():
        if record(extracted/game.name/name)!=expected: raise RuntimeError('Extraído distinto: '+name)
    manifest = {'version':VERSION,'source_commit':SOURCE,'packaging_commit':current,'status':'pendiente_revision_humana','no_runtime_changes':True,'source_files_checked_against_git':len(members),'inner_game_files':inner,'files':{str(p.relative_to(output)).replace('\\','/'):record(p) for p in sorted(output.rglob('*')) if p.is_file()}}
    dump(output/'MANIFIESTO.json',manifest)
    hashes = {p.name:sha(p) for p in (game_zip,source_zip,reversal,output/'MANIFIESTO.json')}
    write(output/'SHA256SUMS.txt','\n'.join(value+'  '+name for name,value in hashes.items()))
    complete = output/'ENTREGA_COMPLETA.zip'
    included = [p for p in output.rglob('*') if p.is_file() and p != complete]
    with zipfile.ZipFile(complete,'w',zipfile.ZIP_STORED) as archive:
        for path in sorted(included): archive.write(path,str(path.relative_to(output)).replace('\\','/'))
    with zipfile.ZipFile(complete) as archive:
        if archive.testzip() is not None: raise RuntimeError('CRC de entrega completa incorrecto.')
    write(output/'SHA256_ENTREGA_COMPLETA.txt',sha(complete)+'  '+complete.name)
    summary = {'version':VERSION,'source_commit':SOURCE,'packaging_commit':current,'output':str(output.relative_to(ROOT)).replace('\\','/'),'extracted_game':str((extracted/game.name).relative_to(ROOT)).replace('\\','/'),'source_files_checked':len(members),'inner_files_checked':len(inner),'archives_crc':'PASS','artifact_hashes':{p.name:record(p) for p in (game_zip,source_zip,reversal,complete)},'three_human_reviews':'pendientes','published':False}
    dump(ROOT/'docs/evidencias/E15_paquete.json',summary)
    print(json.dumps(summary,ensure_ascii=False),flush=True)

if __name__ == '__main__': main()
