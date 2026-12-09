"""Audita el catálogo V8 y verifica el sello de contenido sin plugins externos."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import sys
import wave

ROOT = Path(__file__).resolve().parent.parent
LOCK = ROOT / 'docs/evidencias/E12_contenido_bloqueado.json'
REPORT = ROOT / 'docs/evidencias/E12_auditoria.json'
KINDS = {'checkpoint', 'talk', 'door', 'arena_door', 'branch', 'map_shortcut', 'map_shortcut_return', 'archive', 'record', 'anchor_pickup', 'bridge_console', 'testimony', 'anchor_port', 'origin', 'discharge', 'mara_after', 'recap', 'closure', 'prepare_return'}
CHECKPOINTS = {'S01_CP', 'S06_CP', 'S07_CP', 'S12_CP', 'S16_CP', 'S18_CP'}

def read_json(path):
    def unique(pairs):
        value = {}
        for key, item in pairs:
            if key in value:
                raise ValueError('Clave JSON duplicada: ' + key)
            value[key] = item
        return value
    return json.loads(path.read_text(encoding='utf-8-sig'), object_pairs_hook=unique)

def validate_rooms(rooms):
    errors = []
    expected = {f'S{i:02}' for i in range(1, 19)}
    if set(rooms) != expected:
        errors.append('El catálogo debe contener exactamente S01–S18.')
    ids, checkpoints, graph = set(), set(), {}
    for room_id, room in rooms.items():
        graph[room_id] = []
        if not room.get('name') or not room.get('hint') or room.get('gray', False):
            errors.append(room_id + ': nombre/pista ausente o sala gris.')
        if re.search(r'debug|sustituto|provisional|simulad[oa]|por implementar', json.dumps(room, ensure_ascii=False), re.I):
            errors.append(room_id + ': referencia provisional visible.')
        for collection in ['points', 'echoes', 'gates']:
            for entry in room.get(collection, []):
                identity = entry.get('id')
                if not identity or identity in ids:
                    errors.append(room_id + ': identificador ausente o repetido: ' + str(identity))
                ids.add(identity)
                at = entry.get('at', [])
                if len(at) != 2 or not 0 <= at[0] <= room['width'] or not -120 <= at[1] < 260:
                    errors.append(room_id + ': punto fuera de la sala: ' + str(identity))
                if collection == 'echoes' and entry.get('powered') is not True:
                    errors.append(room_id + ': el catálogo alfa usa terminales alimentados para sus recorridos.')
        gate_ids = {entry['id'] for entry in room['gates']}
        for point in room['points']:
            if 'interaction_reach' in point:
                reach = point['interaction_reach']
                if not isinstance(reach, list) or len(reach) != 2 or not all(isinstance(v, (int, float)) and 0 < v <= 64 for v in reach):
                    errors.append(room_id + ': alcance de interacción inválido.')
            if point['kind'] not in KINDS:
                errors.append(room_id + ': interacción no implementada: ' + point['kind'])
            if point['kind'] == 'checkpoint': checkpoints.add(point['id'])
            if point['kind'] == 'branch' and point.get('gate') not in gate_ids:
                errors.append(room_id + ': ramal sin barrera real.')
            if 'to' in point:
                target = rooms.get(point['to'])
                spawn = point.get('spawn', [])
                if target is None:
                    errors.append(room_id + ': puerta hacia sala inexistente.')
                elif len(spawn) != 2 or not 0 <= spawn[0] <= target['width'] or not -120 <= spawn[1] < 260:
                    errors.append(room_id + ': destino de puerta fuera de límites.')
                else: graph[room_id].append(point['to'])
        for enemy in room['enemies']:
            if isinstance(enemy, dict) and enemy.get('kind') not in {'acechador', 'guardian', 'devorador'}:
                errors.append(room_id + ': enemigo fuera del alcance.')
    if checkpoints != CHECKPOINTS: errors.append('Checkpoints distintos de los seis acordados.')
    reached, pending = set(), ['S01']
    while pending:
        room_id = pending.pop()
        if room_id in reached: continue
        reached.add(room_id)
        pending.extend(graph.get(room_id, []))
    if reached != expected: errors.append('Hay salas sin conexión desde S01.')
    return errors

def inventory():
    extensions = {'.gd', '.tscn', '.tres', '.json', '.png', '.wav'}
    result = {}
    for directory in ['scripts', 'scenes', 'resources', 'assets/game', 'assets/ui', 'assets/audio']:
        for path in sorted((ROOT / directory).rglob('*')):
            if path.is_file() and path.suffix in extensions:
                result[path.relative_to(ROOT).as_posix()] = hashlib.sha256(path.read_bytes()).hexdigest()
    for filename in ['project.godot', 'export_presets.cfg', 'tool_versions.json']:
        result[filename] = hashlib.sha256((ROOT / filename).read_bytes()).hexdigest()
    return result

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--freeze', action='store_true', help='Registrar una nueva base para revisión humana, sin aprobarla.')
    parser.add_argument('--check', action='store_true', help='Comprobar cambios respecto al sello registrado.')
    parser.add_argument('--stage', choices=['E12', 'E13', 'E14', 'VIVO_V1'], default='E12', help='Conservar los sellos anteriores y verificar la etapa indicada.')
    args = parser.parse_args()
    lock_path = ROOT / f'docs/evidencias/{args.stage}_contenido_bloqueado.json'
    report_path = ROOT / f'docs/evidencias/{args.stage}_auditoria.json'
    version = re.search(r'config/version="([^"]+)"', (ROOT / 'project.godot').read_text(encoding='utf-8-sig')).group(1)
    rooms = read_json(ROOT / 'resources/final_campaign.json')
    errors = validate_rooms(rooms)
    for room_id in rooms:
        scene = ROOT / f'scenes/map_v8/{room_id}.tscn'
        if not scene.is_file() or f'room_id = "{room_id}"' not in scene.read_text(encoding='utf-8-sig'):
            errors.append(room_id + ': escena ausente o ID incongruente.')
    endings = read_json(ROOT / 'resources/endings.json')
    for identity in ['ARCHIVO', 'OLVIDO', 'TRANSFORMACION']:
        if not all(endings.get(identity, {}).get(k) for k in ['title', 'cost', 'epilogue']):
            errors.append('Final incompleto: ' + identity)
        if not (ROOT / f'assets/game/ending_{identity.lower()}.png').is_file():
            errors.append('Imagen de final ausente: ' + identity)
    audio = []
    for path in sorted((ROOT / 'assets').rglob('*.wav')):
        with wave.open(str(path)) as stream:
            duration = stream.getnframes() / stream.getframerate()
            if duration <= 0: errors.append('Audio vacío: ' + path.name)
            audio.append({'path': path.relative_to(ROOT).as_posix(), 'seconds': duration, 'channels': stream.getnchannels()})
    # Verifica referencias literales a recursos, dejando las rutas construidas al render/recorrido.
    for path in list((ROOT / 'scripts').rglob('*.gd')) + list((ROOT / 'scenes').rglob('*.tscn')):
        for reference in re.findall(r'"res://([^"\n]+\.(?:gd|tscn|tres|png|wav|json))"', path.read_text(encoding='utf-8-sig')):
            if '%' not in reference and not (ROOT / reference).is_file():
                errors.append(str(path.relative_to(ROOT)) + ': recurso ausente: ' + reference)
    files = inventory()
    if args.check:
        if not lock_path.is_file(): errors.append('No existe sello de contenido para comprobar.')
        else:
            frozen = read_json(lock_path)['sha256']
            changes = sorted(set(frozen) ^ set(files) | {k for k in set(frozen) & set(files) if frozen[k] != files[k]})
            errors.extend('Cambio respecto al catálogo: ' + p for p in changes)
    report = {'version': version, 'ok': not errors, 'errors': errors, 'rooms': [{'id': identity, 'name': room['name'], 'points': len(room['points']), 'echoes': len(room['echoes']), 'enemies': len(room['enemies'])} for identity, room in rooms.items()], 'audio': audio, 'inventoried_files': len(files), 'limits': ['La conectividad estática no prueba la dificultad ni la transitabilidad física.', 'El recorrido físico y las pruebas de finales se registran por separado.', 'Las escenas históricas permanecen como referencias fuera de la ruta normal.']}
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    if args.freeze and not errors:
        lock_path.write_text(json.dumps({'version': report['version'], 'status': 'pruebas_externas_pendientes' if args.stage == 'E13' else 'pendiente_revision_humana', 'policy': 'Tras aceptación E12: solo correcciones y ajustes de V8; cambios requieren nueva evidencia.', 'sha256': files}, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(args.stage+'_CONTENT_AUDIT:', 'PASS' if not errors else 'FAIL', f'· {len(rooms)} salas · {len(files)} archivos · {len(audio)} WAV')
    for error in errors: print('ERROR:', error)
    return 1 if errors else 0

if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    raise SystemExit(main())
