# E06: conexiones del mapa provisional

Registro activo: resources/map_v8_gray.json. S01–S18, seis checkpoints. Las coordenadas son pies de Nero; las llegadas se comprueban sin solapar sólidos. Los enlaces admiten retorno salvo la arena real de Centinela mientras está activa.

| Origen | Puerta estable | Destino | Llegada x,y | Requisito |
|---|---|---|---|---|
| S01 | S01_S06 | S06 | 480,144 | Ya abierto S06_TO_S01 |
| S01 | S01_S02 | S02 | 40,144 | Libre |
| S02 | S02_S01 | S01 | 450,144 | Libre |
| S02 | S02_S03 | S03 | 40,144 | Libre |
| S03 | S03_S02 | S02 | 450,144 | Libre |
| S03 | S03_S05 | S05 | 40,144 | H1: cargado rompe S03_GATE_S05 |
| S03 | S03_S04 | S04 | 40,144 | Libre |
| S04 | S04_S03 | S03 | 565,144 | Centinela vencido |
| S04 | S04_S06 | S06 | 40,144 | Centinela vencido |
| S05 | S05_S03 | S03 | 372,100 | Libre |
| S06 | S06_S04 | S04 | 450,144 | Libre |
| S06 | S06_SHORTCUT | S01 | 360,144 | Abrir y guardar S06_TO_S01 |
| S06 | S06_S07 | S07 | 48,144 | H1 |
| S06 | S12_TO_S06_RETURN | S12 | 470,144 | Ya abierto S12_TO_S06 |
| S07 | S07_S06 | S06 | 560,144 | Libre |
| S07 | S07_S08 | S08 | 48,144 | Libre |
| S08 | S08_S07 | S07 | 560,144 | Libre |
| S08 | S08_S09 | S09 | 48,144 | Libre |
| S09 | S09_S08 | S08 | 560,144 | Libre |
| S09 | S09_S10 | S10 | 48,144 | H3_DEBUG |
| S10 | S10_S09 | S09 | 560,144 | Libre |
| S10 | S10_S12 | S12 | 48,144 | H3_DEBUG |
| S10 | S10_S11 | S11 | 48,144 | Libre |
| S11 | S11_S10 | S10 | 350,144 | Libre |
| S12 | S12_S10 | S10 | 560,144 | H3_DEBUG |
| S12 | S12_S13 | S13 | 48,144 | H3_DEBUG |
| S12 | S12_TO_S06_OPEN | S06 | 520,144 | Abrir y guardar S12_TO_S06 |
| S12 | S16_TO_S12_RETURN | S16 | 470,144 | Ya abierto S16_TO_S12 |
| S13 | S13_S12 | S12 | 560,144 | Libre |
| S13 | S13_S14 | S14 | 48,144 | Libre |
| S14 | S14_S13 | S13 | 560,144 | Libre |
| S14 | S14_S15 | S15 | 48,144 | E06_DEBUG_MARA |
| S15 | S15_S14 | S14 | 560,144 | Libre |
| S15 | S15_S16 | S16 | 48,144 | Libre |
| S16 | S16_S15 | S15 | 560,144 | Libre |
| S16 | S16_S17 | S17 | 48,144 | Libre |
| S16 | S16_TO_S12_OPEN | S12 | 520,144 | Abrir y guardar S16_TO_S12 |
| S17 | S17_S16 | S16 | 560,144 | Libre |
| S17 | S17_S18 | S18 | 48,144 | E06_DEBUG_HORIZON |
| S18 | S18_S17 | S17 | 560,144 | Libre |

Bloqueos físicos adicionales: S03_GATE_S05 (ramal superior, H1+cargado); S06_GATE_EXIT (compuerta, H1+cargado). No consumen energía. H3_DEBUG se habilita únicamente con el marcador E06_DEBUG_H3 en S09 y no implementa Ancla. E06_DEBUG_MARA y E06_DEBUG_HORIZON solo sustituyen encuentros para inspeccionar conexiones.

Checkpoints: S01_CP, S06_CP, S07_CP, S12_CP, S16_CP y S18_CP. El último exige E06_DEBUG_HORIZON y representa recuperación técnica simulada; sin ese flag, cargar S18 retorna a S16. No hay finales implementados.
