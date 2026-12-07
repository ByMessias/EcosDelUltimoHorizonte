"""Pruebas del control de catálogo con datos alterados, sin tocar la campaña."""
import copy
import tempfile
import unittest
from pathlib import Path
from audit_alpha import ROOT, read_json, validate_rooms

class ContentAuditTests(unittest.TestCase):
    def setUp(self):
        self.rooms = copy.deepcopy(read_json(ROOT / 'resources/final_campaign.json'))

    def test_current_campaign_is_valid(self):
        self.assertEqual(validate_rooms(self.rooms), [])

    def test_duplicate_persistent_id_is_rejected(self):
        self.rooms['S02']['echoes'][0]['id'] = 'ORUN'
        self.assertTrue(any('repetido' in error for error in validate_rooms(self.rooms)))

    def test_missing_door_destination_and_spawn_are_rejected(self):
        self.rooms['S01']['points'][-1]['to'] = 'S99'
        self.assertTrue(any('inexistente' in error for error in validate_rooms(self.rooms)))
        self.rooms['S01']['points'][-1]['to'] = 'S02'
        self.rooms['S01']['points'][-1]['spawn'] = [900, 144]
        self.assertTrue(any('fuera de límites' in error for error in validate_rooms(self.rooms)))

    def test_unknown_interaction_and_unpowered_route_are_rejected(self):
        self.rooms['S02']['points'][1]['kind'] = 'unimplemented_terminal'
        self.rooms['S02']['echoes'][0]['powered'] = False
        errors = validate_rooms(self.rooms)
        self.assertTrue(any('no implementada' in error for error in errors))
        self.assertTrue(any('alimentados' in error for error in errors))

    def test_visible_debug_substitute_is_rejected(self):
        self.rooms['S15']['hint'] = 'Activar sustituto simulado'
        self.assertTrue(any('provisional' in error for error in validate_rooms(self.rooms)))

    def test_duplicate_json_key_never_silently_hides_content(self):
        with tempfile.TemporaryDirectory(prefix='ecos-alpha-audit-') as directory:
            path = Path(directory) / 'duplicate.json'
            path.write_text('{"S01": {}, "S01": {}}', encoding='utf-8')
            with self.assertRaises(ValueError): read_json(path)

if __name__ == '__main__':
    unittest.main()
