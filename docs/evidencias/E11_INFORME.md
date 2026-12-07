# E11 · Informe de entrega 0.6.0-e11

Fecha: 2026-12-06. Base Git: `3bfe23d`. Cambios locales sin commit ni publicación. Godot 4.7.2 y GUT 9.7.1; sin actualizaciones ni plugins nuevos. E11 implementada pendiente de revisión humana; E12 no iniciada.

## Objetivo resuelto

Mapa esquemático con exploración persistente y conexiones del mundo; acceso desde Tab/Vista o pausa. Diario integrado con objetivo principal y encargos existentes. Reasignación persistente de teclado/ratón y mando por separado, cancelación y restauración segura. Música de los tres sectores, arenas y epílogos; efectos de movimiento, acciones, daño y jefes. Reducción independiente de destellos. Conservación de la campaña y los finales existentes.

## Archivos

Nuevos: `scripts/ui/{input_bindings,campaign_map,journey_goal,e11_smoke}.gd`, `scripts/audio/campaign_audio.gd`, `resources/campaign_audio.json`, `assets/audio/` (15 WAV y procedencia), `tools/{generate_campaign_audio.py,capture_e11.gd,verify_e11.ps1}`, `tests/test_e11.gd`, `docs/E11_INTERFAZ_AUDIO.md` y evidencias E11.

Integraciones: `scripts/final_campaign.gd` crea el audio y registra las visitas mediante el progreso existente; `nero_combat.gd` y `echo_controller.gd` emiten señales de presentación sin alterar reglas. `scripts/ui/game_menu.gd`, `title_screen.gd`, `sector_overlay.gd` y `finale_overlay.gd` incorporan páginas, entrada, rutas de ensayo y ayudas actualizadas. `scenes/ui/game_menu.tscn` sigue el foco dentro del panel desplazable. `menu_preferences.gd`, `motion_settings.gd` y `motion_fx.gd` añaden el ajuste de destellos. `project.godot` registra versión, mapa y corrección de RB; se conserva C para carga histórica. README, ESTADO y tool_versions documentan el resultado.

Se preservaron cambios ajenos previos, incluido `resources/final_campaign.json`, que ya estaba modificado antes del encargo. No se editó ese archivo en E11. No se sobrescribieron ejecutables ni paquetes anteriores.

## Comandos y resultados

Comando reproducible: `./tools/verify_e11.ps1 -Export -Render`.

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Importación de recursos y scripts | Sin errores | E11_import.log |
| Regresión completa | 124/124 pruebas; 1.523 aserciones; 17 scripts; 110,176 s | E11_tests.log |
| Render OpenGL real | Siete vistas guardadas; sin errores | E11_render.log y E11_*.png |
| Exportación Windows | Correcta | E11_export.log |
| Menú en el ejecutable | MENU_EXPORT: PASS | E11_executable.log |
| Mapa, reasignación, diario y persistencia en el ejecutable | E11_EXPORT: PASS | E11_campaign_executable.log |
| Tres finales en el ejecutable | E09_E10_EXPORT: PASS | E11_finales.log |
| Repetición de pruebas afectadas tras ajustes finales de presentación | 11/11 E11 y 9/9 menú | E11_targeted.log, E11_menu_regression.log |
| Paquete ZIP | CRC correcto; SHA256 del ejecutable interior coincide | E11_release.json |
| Espacios de Git | git diff --check correcto; solo avisos de normalización de fin de línea | Comando ejecutado |

Todas las pruebas y capturas usan rutas `user://tests/` y/o APPDATA bajo `.tools/test-profile`, sin borrar partidas reales. La primera importación aislada encontró restricciones de permisos de Godot; se repitió con perfil separado y ejecución autorizada fuera del aislamiento. El log final de importación está limpio. No se usó MCP para modificar escenas abiertas.

Las pruebas añadidas verifican escrituras y cargas reales, rechazo de conflictos, cambios efectivos de InputMap con eventos sintéticos, restauración, cancelación, fallo de escritura, archivos de controles inválidos, congelación del temporizador de Mara, lectura de atajos/barreras, daño y disparo de efectos sin cambiar el guardado, persistencia de destellos y música de epílogo con el mundo pausado. La regresión de daño, guardado y finales anteriores permanece.

Headless no reproduce audio: verifica recursos, buses y estados, sin prometer escucha. La ejecución gráfica inicializa y libera reproductores reales. Se inspeccionaron las siete capturas: pausa, mapa inicial, mapa completo, diario, reasignación, captura de entrada y opciones. La captura de mapa completo visita salas mediante el guion de revisión; no equivale a una partida manual completa.

## Entregables

- `entregas/Ecos-E11.exe`: campaña normal 0.6.0-e11, 120.959.448 bytes.
- `entregas/Probar-E11.cmd`: arranque con campaña y preferencias nuevas aisladas en cada ejecución.
- `entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.6.0-Windows.zip`: 49.315.508 bytes; ejecutable Windows de 64 bits y LEEME, sin requerir Godot.
- `E11_release.json`: versión, base y hashes de los tres archivos.

## Revisión pendiente y límites

Probar Tab, consultar el siguiente objetivo, reasignar salto a K, probarlo y restaurar. Verificar la persistencia cerrando y abriendo la campaña normal; el lanzador aislado crea otro perfil en cada arranque. Escuchar cambios entre sectores/arena/epílogo y probar volúmenes. Recorrido completo de revisión en `docs/E11_INTERFAZ_AUDIO.md`.

No se declara probado mando físico, escucha subjetiva, rendimiento, otras proporciones de pantalla o equipos alternativos. Las reasignaciones se validan con eventos sintéticos; necesitan revisión física. El mapa no añade viaje rápido ni editor de salas. Las partidas antiguas muestran solo exploración que pueda conocerse. El pulido artístico diferido y los recursos provisionales se auditan en E12. Publicación, actualización de GitHub y aprobación de la etapa no se hicieron automáticamente.
