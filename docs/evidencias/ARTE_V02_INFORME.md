# ARTE-V02 — evidencia de integración visual

Fecha: 2026-10-25. Versión: 0.2.1-art-v02. Sin commit; índice de Git previo conservado. Entrega pendiente de revisión humana. E06 sigue pendiente y E07 no se ha implementado.

## Resultado

Recursos del equipo integrados en la campaña existente: tres familias para 18 salas, Nero animado, Acechador y Centinela animados, objetos/puertas/Ecos, reparto estático, HUD y efectos. Se prepararon además variantes gráficas de enemigos, presentaciones de jefes, tres composiciones de epílogo y tema de interfaz. Galería independiente de siete páginas.

Las mecánicas, datos de niveles, colisiones, controles, temporizadores y formato de guardado permanecen en V8. Las filas Walk/Crouch del prototipo no añaden acciones. Los marcadores de futuros encuentros siguen rotulados PRUEBA; sus gráficos nuevos no los convierten en combates o diálogos completos.

## Archivos de esta entrega

- assets/game/: atlas normalizados, tres familias, objetos, figuras, escudo/depósito, epílogos, fuentes complementarias y PROCEDENCIA.md.
- resources/team_art_manifest.json, presentation_catalog.json y game_theme.tres: procedencia, configuración y estilo reutilizable.
- scripts/presentation/: adaptador de actor, residuo de muerte, decoración, HUD, variantes, jefes, composición de epílogos y galería.
- scripts/nero.gd, stalker.gd y centinel.gd: adjuntan presentación; muerte gráfica separada de la lógica. Se reemplaza dibujo provisional.
- scripts/sector_room.gd y sector_overlay.gd: decoración y presentación de interfaz, manteniendo construcción física e interacción.
- scripts/map_v8.gd: argumento de revisión --art-gallery que abre la galería antes de cargar una campaña; no altera el recorrido normal.
- scripts/echo_controller.gd, echo_platform.gd, rupture_gate.gd y nero_combat.gd: pulso y dibujo de superficies, barreras y efectos. Sin cambios de reglas.
- scripts/art_review/nero_skin.gd y stalker_skin.gd: evitan duplicar el dibujo antiguo al revisar muestras históricas.
- scenes/art_review/galeria_equipo.tscn, jefes_visuales.tscn y epilogos_visuales.tscn: revisión aislada.
- tools/build_team_art.gd, capture_team_art.gd y verify_art_v02.ps1: preparación y comprobación reproducibles.
- project.godot: versión de entrega; export_presets.cfg: exclusión de fuentes gráficas crudas del ejecutable.
- tests/test_art_v02.gd: comportamiento de presentación y conservación de relojes/geometría.
- docs/ARTE_V02_INTEGRACION.md, ESTADO.md, DIRECCION_ARTISTICA_V01.md y tool_versions.json: registro de decisiones/estado, sin actualizar motor ni addons.

## Comprobaciones

Motor 4.7.2.stable.official.ed1daf0bf y GUT 9.7.1. No había herramientas MCP de Godot expuestas en esta sesión al enumerarlas; se usaron archivos y el ejecutable registrado. No se modificaron los puentes existentes.

Comando de verificación: ./tools/verify_art_v02.ps1 -Export -Render. APPDATA se aísla en .tools/test-profile y las campañas de tests/smoke usan rutas de prueba.

- Preparación: 25 fuentes del equipo normalizadas; 72 frames de Nero y 40 por cada atlas enemigo. Todos los frames pasan comprobación de encaje; el manifiesto registra rectángulos y SHA-256. Log ARTE_V02_build.log.
- Importación final: sin errores de parseo/compilación. Log ARTE_V02_import.log.
- Regresión final: 56 tests en diez scripts, 637 aserciones, todos pasan. Log ARTE_V02_tests.log. Incluye suelo/movimiento, salto/esquiva, Eco, daño, guardado, boss, puertas/atajos y recorrido del mapa ya cubiertos por E02–E06.
- Las cuatro pruebas nuevas comprueban carga/impacto gráfico sin cambiar relojes de combate, avance de fotogramas, daño/curación/pulso y pausa, presencia de decoración en 18 salas sin mutar geometría, y desaparición de colisión antes de finalizar el residuo visual de muerte.
- Render real OpenGL: 18 capturas de salas y mosaico; siete páginas de galería; tres composiciones de epílogo. Se inspeccionaron el mosaico y las siete páginas; los recursos complementarios se comprobaron sobre fondo oscuro y con pivote común. No se declara pixel art estrictamente indexado o libre de todo halo a cualquier escala.
- Exportación Windows completada; ejecutable entregas/Ecos-ARTE-V02.exe. Smoke del ejecutable: E06_EXPORT_MAP: PASS, con almacenamiento aislado. Logs ARTE_V02_export.log y ARTE_V02_executable.log.
- Galería exportada comprobada: -- --art-gallery abre la escena con ARTE_V02_GALLERY_ROUTE antes de cargar la campaña, sin errores. Ver-Galeria-ARTE-V02.cmd usa esa ruta; la plantilla release no permite sustituir directamente la escena por argumento de ruta. Log ARTE_V02_galeria_exportada.log.
- Código de salida y errores de log se comprueban en el verificador, evitando que una salida 0 o una prueba omitida oculten un fallo.

Durante el trabajo se corrigieron un error de inferencia de tipo en una prueba y el lanzador PowerShell, que debe usar una tubería para esperar correctamente al ejecutable gráfico de Godot. Las importaciones/exportaciones restringidas iniciales se repitieron correctamente con permisos para los temporales del motor. Los logs finales corresponden a las ejecuciones válidas; no se contabilizaron como aprobación los intentos fallidos.

La revisión gráfica detectó además que el escudo y el depósito necesitaban referencias de textura persistentes; se corrigieron con preload y se revisó de nuevo su captura. No se aceptaron los rectángulos blancos del primer intento como gráficos válidos.

## Límites y siguiente revisión

No se hicieron pruebas físicas de mando, partida humana completa ni medición sostenida de rendimiento. No se implementaron E07–E11. Las vistas de jefes, variantes, epílogos y menús son recursos preparados para esos sistemas: necesitan sincronización y comprobación en su contexto jugable. Mara utiliza figura estática con movimiento de presentación y sondas, no una hoja corporal nueva de todas las acciones. La procedencia/licencia de los materiales originales del equipo debe completarse por sus autores antes de distribución pública.

Revisión: probar el ejecutable, revisar la galería con TAB y registrar cambios de escala, lectura, animación y composición. La elección de recursos por el usuario autoriza esta integración; no se registra como aceptación automática del acabado producido. Aprobar/corregir ARTE-V02 y la revisión pendiente de E06 antes de continuar etapas.
