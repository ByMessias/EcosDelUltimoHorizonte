"""Prepara la entrega local integrada; no publica ni modifica partidas."""
from pathlib import Path
import hashlib
import json
import shutil
import subprocess
import zipfile

root=Path(__file__).resolve().parent.parent
commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
if subprocess.check_output(['git','diff','HEAD','--','scripts','resources','assets','scenes','project.godot'],cwd=root,text=True).strip():
    raise SystemExit('Registrar el código del juego antes de empaquetar.')
lock=json.loads((root/'docs/evidencias/VIVO_V1_contenido_bloqueado.json').read_text(encoding='utf-8'))
for name,expected in lock['sha256'].items():
    if hashlib.sha256((root/name).read_bytes()).hexdigest()!=expected: raise SystemExit('Fuente cambió: '+name)
work=root/'.tools'/('living_package_'+commit[:12])
package=work/'Ecos-del-Ultimo-Horizonte'
package.mkdir(parents=True,exist_ok=False)
def write(path,text): path.write_text(text.rstrip()+'\n',encoding='utf-8',newline='\n')
def record(path): return {'bytes':path.stat().st_size,'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
for ext in ('exe','pck'): shutil.copy2(root/f'entregas/Ecos-Vivo.{ext}',package/f'Ecos-Vivo.{ext}')
for source,target in [('docs/CREDITOS_CONTENIDO.md','CREDITOS.txt'),('docs/LICENCIAS_GODOT.json','LICENCIAS_GODOT.json'),('docs/evidencias/VIVO_V1_REVISION.txt','REVISION.txt')]: shutil.copy2(root/source,package/target)
write(package/'Probar-sin-cambiar-partida.cmd','@echo off\n"%~dp0Ecos-Vivo.exe" -- --menu-review')
write(root/'entregas/Probar-Vivo.cmd','@echo off\n"%~dp0Ecos-Vivo.exe" -- --menu-review')
write(package/'LEEME.txt','''ECOS DEL ÚLTIMO HORIZONTE — 0.9.0-vivo
Integración VIVO-V1 para revisión humana. Extraer toda la carpeta y abrir
Ecos-Vivo.exe con Ecos-Vivo.pck al lado. No requiere instalar Godot.

NOVEDADES
Prólogo y despertar al iniciar campaña, omisibles con Esc/Menú. Si se cierra
a mitad, Continuar reanuda el prólogo pendiente; una vez terminado no se repite.
Diálogos progresivos: F/Y o Enter/A completa y avanza; Esc cierra. Clic también
avanza. Orun: Taller por botón o Tab/Vista durante su conversación.
Fragmentos únicos de exploración y combate. Tres mejoras opcionales, dos
niveles cada una. Ni accesos ni finales requieren compras. No se duplican
fragmentos al reaparecer enemigos, morir, cargar o regresar de un final.
Enemigos con presentación ajustada, puertas con destino/bloqueo y fondos
por capas. Movimiento reducido mantiene avisos y reduce desplazamientos.
HUD minimalista: barras pequeñas, objetivo breve, avisos contextuales y
tarjetas de texto cortas. El diario y la pausa contienen información completa.
Voces sintéticas opcionales: requieren una voz española instalada en el
sistema. Si no hay, funcionan los subtítulos. Desactivar/regular en Opciones.

PROBAR SIN REEMPLAZAR TU CAMPAÑA
El lanzador aislado crea un perfil nuevo cada vez: siempre empieza de cero,
incluido el prólogo. No usarlo para comprobar Continuar entre dos arranques.
El EXE normal usa la campaña compatible y confirma Nueva partida antes de
sustituirla, conservando copia. Antes de cambiar de versión, cerrar el juego
y copiar la carpeta de datos si se quiere conservar un respaldo adicional:
%APPDATA%/Godot/app_userdata/Ecos del Último Horizonte/
No borrar datos para actualizar. No mezclar EXE y PCK de versiones distintas.

CONTROLES ORIGINALES, REASIGNABLES
A/D mover, Espacio saltar, Mayús esquivar, clic atacar/cargar, E Eco/Ancla,
F interactuar, Q curar, G modo Ancla, Tab mapa, J diario, Esc pausa,
C cargar checkpoint. F8 efectos reducidos. Controles completos en el menú.
Mando: palanca, A salto, B esquiva, X ataque, Y interacción, LT Eco,
RB curar, Vista mapa, Menú pausa, arriba Ancla y abajo diario.

REVISIÓN
Rellenar REVISION.txt. Pendientes: valoración de interfaz, voces, dificultad
y ritmo; mando físico y segundo equipo; permisos/funciones del arte del equipo.
Voces del sistema no equivalen a doblaje humano. No se promete duración ni
rendimiento mínimo en otro equipo. Las entregas anteriores se conservan.
BUILDINFO.json identifica el commit exacto y las huellas de EXE/PCK.
''')
build={'version':'0.9.0-vivo','source_commit':commit,'godot':'4.7.2','gut':'9.7.1','status':'pendiente_revision_humana','runtime_files':len(lock['sha256']),'files':{p.name:record(p) for p in package.glob('Ecos-Vivo.*')}}
write(package/'BUILDINFO.json',json.dumps(build,ensure_ascii=False,indent=2))
archive=root/'entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.9.0-Vivo-Windows.zip'
if archive.exists(): raise SystemExit('El ZIP ya existe: no se sobrescribe automáticamente.')
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    for p in sorted(package.iterdir()): z.write(p,package.name+'/'+p.name)
with zipfile.ZipFile(archive) as z:
    if z.testzip() is not None: raise RuntimeError('CRC incorrecto.')
    for name,data in build['files'].items():
        if hashlib.sha256(z.read(package.name+'/'+name)).hexdigest()!=data['sha256']: raise RuntimeError('Binario alterado en ZIP.')
    z.extractall(work/'extraido')
result={**build,'archive':{'path':archive.relative_to(root).as_posix(),**record(archive)},'extracted_game':(work/'extraido'/package.name).relative_to(root).as_posix(),'published':False}
write(root/'docs/evidencias/VIVO_V1_release.json',json.dumps(result,ensure_ascii=False,indent=2))
print(json.dumps(result,ensure_ascii=False))
