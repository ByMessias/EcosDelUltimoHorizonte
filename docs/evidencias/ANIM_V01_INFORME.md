# Entrega ANIM-V01 — 2026-10-27

Versión **0.4.1-anim-v01**, sobre E08. Pendiente de revisión humana. El usuario solicita mejorar todas las animaciones de personajes y enemigos. E09 no se inicia y E08 no se marca aceptada por esta solicitud.

## Resultado

Se añade una pasada de presentación a las acciones actuales: poses con peso, anticipación y recuperación; apoyo, despegue y aterrizaje; esquiva con copias y línea de velocidad; combo con arco móvil; carga progresiva y ruptura dorada; chispas de impacto; daño, curación, Pulso y muertes. Guardián y Devorador mantienen sus piezas de silueta unidas a la postura. El drenaje conserva el coral que lo diferencia del Ancla.

Las figuras de diálogo respiran y se balancean ligeramente sobre su imagen existente. Mara/Horizonte conservan su condición de vistas previas; se pule su presentación sin patrones de jefe nuevos. No se atribuyen ciclos dibujados nuevos a imágenes estáticas.

Se incluye un visor aislado de 17 muestras con acciones del juego real, repetición y comparación de efectos completos/reducidos con F8. El juego normal sigue teniendo los tres arquetipos de E08 y los datos de progreso anteriores. Las notificaciones de presentación no deciden daño, gasto de energía o recompensas.

## Archivos de implementación

| Grupo | Archivos |
|---|---|
| Parámetros y partículas nuevos | `resources/motion_settings.tres`, `scripts/presentation/motion_settings.gd`, `scripts/presentation/motion_fx.gd` |
| Presentación de actores | `scripts/presentation/actor_art.gd`, `enemy_accents.gd`, `death_art.gd` |
| Reparto y vistas previas | `scripts/presentation/room_art.gd`, `boss_art.gd` |
| Notificación de impactos/curación, arcos y vínculo | `scripts/nero_combat.gd`, `guardian.gd`, `centinel.gd`, `devorador.gd` |
| Visor y ruta de arranque | `scripts/presentation/animation_review.gd`, `scenes/art_review/animaciones.tscn`, `scripts/sector03.gd` |
| Pruebas | `tests/test_animation_polish.gd` |
| Reproducción | `tools/verify_animations.ps1`, `tools/capture_animations.gd` |
| Versión y documentación | `project.godot`, `README.md`, `tool_versions.json`, `docs/ESTADO.md`, `docs/ANIMACIONES_V01.md`, `docs/INCIDENCIAS_VISUALES.md` |

Se generan los `.uid` correspondientes desde Godot. No se cambia el motor, GUT, archivos de atlas, configuración de daño/movimiento, datos de salas ni esquema de guardado. No hay commit; se conserva la rama main y el índice previo con trabajo existente.

## Verificación automática

Comando final: `./tools/verify_animations.ps1 -Export -Render`.

| Comprobación | Resultado y evidencia |
|---|---|
| Importación Godot 4.7.2 | Sin errores; `ANIM_V01_import.log` |
| Regresión GUT 9.7.1 | **85/85 pruebas, 943 aserciones, 13 scripts**, 103,101 s; `ANIM_V01_tests.log` |
| Render real OpenGL | 17 acciones × 8 imágenes = **136 capturas**; `ANIM_V01_render.log`, directorio `ANIM_V01_frames/` y `ANIM_V01_contacto.png` |
| Exportación Windows | Terminada; `ANIM_V01_export.log` |
| Arranque del ejecutable y comportamiento E08 | `E08_EXPORT_ENEMIES: PASS`; `ANIM_V01_executable.log` |
| Visor exportado | Ruta aislada iniciada y ciclo de las 17 muestras sin errores; `ANIM_V01_visor_exportado.log` |
| Juego exportado de revisión | Inicio en S08 con H1/H3 y partida aislada; `ANIM_V01_juego_exportado.log` |
| Formato Git | `git diff --check` pasa; avisos de normalización LF/CRLF del entorno sin errores de espacios |

La comprobación final no encuentra `SCRIPT ERROR`, líneas `ERROR` ni advertencias de GUT en los siete registros principales. Los hashes y tamaños del ejecutable y los dos accesos se guardan en `ANIM_V01_release.json`.

Las siete pruebas nuevas ejercitan:

- Estado, colisión, energía y relojes de ataque sin modificaciones desde presentación.
- Escudo que bloquea sin crear impactos aceptados ficticios; H1 rompe y un golpe no multiplica partículas al repetir la consulta.
- Salto y aterrizaje con física real y efectos anclados a los pies.
- Estelas con posición de mundo, limpieza tras teletransporte y supresión con movimiento reducido.
- Contenedores de efectos limitados, caducidad y pausa real del árbol.
- F8 con entrada de Godot y varios actores: alterna una sola vez para todos.
- Recorrido de las 17 muestras en guardado aislado, sin reaparición que escriba una campaña normal ni avance de etapas.

## Revisión visual ejecutada

Se renderizaron las acciones mediante el motor OpenGL y se inspeccionaron la hoja de contacto y fotogramas de esquiva, combo, ruptura, Pulso, Acechador, estocada, vistas previas y muerte. Se corrigieron posiciones del visor que inicialmente colocaban una muestra en un bloque o fuera del suelo. Las capturas finales muestran esas muestras en apoyos válidos y el Pulso sobre un Eco activado realmente.

La secuencia HTML `ANIM_V01_MOVIMIENTO.html` permite elegir la acción y pausar las capturas. Ocho imágenes muestreadas por acción no certifican fluidez de una sesión humana. La revisión de comodidad, gusto artístico y equilibrio percibido se realiza en el ejecutable.

La ruta del proyecto MCP se comprobó como `C:/Users/ByMessias/Downloads/EcosDelUltimoHorizonte`, Godot `4.7.2.stable.official.ed1daf0bf`. Se arrancó específicamente la escena aislada del visor para revisar su salida de depuración. Se corrigieron dos ternarios con tipos mezclados y una variable que ocultaba el nombre de una función. El segundo arranque y su cierre no registraron advertencias ni errores. El resultado se conserva en `ANIM_V01_MCP.json`. Tras las correcciones se repitieron importación, regresión completa, exportación y arranques. Las capturas proceden del script de render, y la entrada automatizada de GUT; no se atribuyen al puente capacidades de captura o mando.

## Entrega y siguiente revisión

- `entregas/Probar-Animaciones.cmd`: visor automático; Tab/Shift+Tab cambia, R repite, F8 alterna efectos.
- `entregas/Jugar-Animaciones.cmd`: recorrido jugable aislado desde S08 con H1/H3.
- `entregas/Ecos-Animaciones.exe`: arranque normal con la campaña compatible.
- `docs/ANIMACIONES_V01.md`: alcance, parámetros y pruebas manuales.

No quedan errores automáticos conocidos en esta entrega. Pendientes: revisión humana en movimiento, prueba física de mando y medición en el hardware objetivo. F8 es una preferencia de sesión; los ajustes persistentes siguen en E11. Los patrones jugables de Mara/Horizonte siguen en E09. VIS-001 no se cierra sin ejemplos/revisión del usuario. ANIM-V01 y E08 quedan pendientes de revisión; no se avanza a la siguiente etapa.
