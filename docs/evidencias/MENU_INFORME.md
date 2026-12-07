# Entrega de menú e inicio sonoro — E11-A

Fecha: **2026-12-02**. Versión **0.5.1-menu**. El usuario solicita menú inicial con controles y apartados habituales, y una entrada épica con sonido inmersivo. Implementado para revisión; resto de E11 pendiente.

## Resultado

El juego inicia con una presentación de 2,8 s saltable y pasa al menú de Continuar, Nueva partida, Controles y cómo jugar, Opciones, Créditos y Salir. Fondo y núcleo reutilizan el arte del juego; hay resonancia animada, partículas leves, fundido y música ambiental estéreo original de 32 s en bucle.

Esc abre una pausa con Reanudar y Volver al inicio, además de controles/opciones/créditos/salida. La simulación se detiene mientras la interfaz y su música siguen activas. Las subpáginas conservan la pausa. Los diálogos y los finales mantienen su propia navegación.

Nueva partida confirma antes de reemplazar y archiva los archivos anteriores. Continuar se habilita por datos válidos y respeta recuperación, migración, decisión S18 e instantánea S16. El título no escribe la campaña por mostrar su estado.

Opciones: volumen general, música, efectos, pantalla completa, movimiento reducido, asistencia de daño al 50 % y Ancla por pulsación. Persisten en configuración separada de la partida. Las teclas visibles se consultan desde el InputMap; la reasignación de controles sigue pendiente.

## Archivos

| Grupo | Archivos |
|---|---|
| Escenas nuevas | `scenes/title_screen.tscn`, `scenes/menu_review.tscn`, `scenes/ui/game_menu.tscn` |
| Interfaz y arranque | `scripts/ui/title_screen.gd`, `game_menu.gd`, `menu_ambience.gd` |
| Partida y preferencias | `scripts/ui/menu_campaign.gd`, `menu_preferences.gd` |
| Integración | `scripts/final_campaign.gd`, `sector_overlay.gd`, `nero_combat.gd`, `scripts/presentation/actor_art.gd` |
| Audio original | Cuatro WAV y `assets/ui/PROCEDENCIA.md`; generador `tools/generate_menu_audio.py` |
| Verificación | `tests/test_start_menu.gd`, `tools/capture_menu.gd`, `tools/verify_menu.ps1` |
| Estado y guía | `project.godot`, `README.md`, `tool_versions.json`, `docs/ESTADO.md`, `docs/MENU_INICIO.md` |

Se conservan Godot 4.7.2, GUT 9.7.1 y recursos previos. No se modifican mapas, jefes, requisitos de final o esquema de campaña. El daño entrante añade un multiplicador de asistencia con valor normal 1,0. El cambio a 0,5 solo ocurre al activarlo en opciones.

El menú se compone visualmente desde `scenes/ui/game_menu.tscn`; su introducción está oculta en el editor y se activa al ejecutar. Las filas de opciones/controles son dinámicas. Se conservan cambios locales previos y no se crea commit ni se publica automáticamente esta actualización.

## Verificación ejecutada

Comando final: **`./tools/verify_menu.ps1 -Export -Render`**.

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Importación | Sin errores | `MENU_import.log` |
| Regresión | **113/113 pruebas, 1.440 aserciones, 16 scripts; 107,911 s** | `MENU_tests.log` |
| Capturas OpenGL | Nueve pantallas; recorrido título → juego → pausa | `MENU_render.log` y `MENU_*.png` |
| Exportación Windows | Terminada | `MENU_export.log` |
| Menú en el binario | **MENU_EXPORT: PASS** | `MENU_executable.log` |
| Tres finales en el binario | **E09_E10_EXPORT: PASS** | `MENU_finales.log` |
| MCP Godot | Proyecto correcto, arranque/cierre sin advertencias ni errores | `MENU_MCP.json` |
| ZIP para compartir | Dos entradas, CRC correcto, SHA256 del ejecutable idéntico al original | `MENU_release.json` |

Las nueve pruebas nuevas ejercitan lectura sin escritura, confirmación/cancelación, conservación de ambas copias previas, reemplazo explícito de datos ilegibles, continuación desde backup, S18 y epílogo, persistencia de opciones, buses de audio, introducción saltable, movimiento reducido, límites visuales, pausa real de un jefe y daño de asistencia sin alterar disponibilidad de finales. También comprueban que los botones principales no tapen la ayuda inferior.

En desarrollo se corrigió un solapamiento del botón Salir con el pie de navegación. Las capturas finales incluyen inicio, introducción, controles, opciones, créditos, confirmación, Continuar y pausa. El render ejecuta la transición al juego y vuelve a abrir opciones desde una pausa real.

## Audio y límites de la comprobación

Los WAV proceden de síntesis propia con Python estándar: ambiente de 32 s, entrada de 2,8 s y dos señales breves. No se ha añadido software, grabación o canción de terceros. Los buses Master/Music/SFX responden a sus ajustes y silencian a cero.

El backend headless no reproduce audio: en ese modo se validan recursos, duración, estado y buses. La ejecución gráfica y el arranque MCP sí activan los reproductores. Se comprobó que sus registros no presentan errores; no se declara escucha humana, valoración de mezcla ni prueba en distintos dispositivos de audio. Esa revisión del sonido queda al usuario.

MCP se verificó sobre `C:/Users/ByMessias/Downloads/EcosDelUltimoHorizonte`. Las imágenes proceden del script de render; las comprobaciones de entrada/estado son de GUT. No se atribuyen a MCP capturas ni simulación de mando. Se detuvo solo el proceso de revisión iniciado por esta tarea.

## Entregables y siguiente revisión

- `entregas/Ecos-Menu.exe`: título normal y campaña compatible.
- `entregas/Probar-Menu.cmd`: perfil aislado nuevo para revisar sin la campaña normal.
- `entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.5.1-Windows.zip`: ejecutable y LEEME para Windows de 64 bits; 48,7 MB, sin instalar Godot.
- `docs/MENU_INICIO.md`: parámetros, archivos, comportamiento y recorrido manual.

Pendiente: gusto y ritmo de la entrada/música, navegación con mando físico y pantallas distintas de la revisión 960×540. E11 aún debe completar mapa, reasignación y audio de campaña. No se declara el juego finalizado ni una nueva aprobación humana. Menú y sonido quedan listos para revisar.
