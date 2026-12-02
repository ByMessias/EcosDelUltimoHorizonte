# E07 — segundo sector y Ancla

Fecha: 2026-10-25. Versión: **0.3.0-e07**. Implementación terminada para revisión humana. E08 no iniciada. Sin commit; índice de Git previo conservado.

## Encargo y aceptación anterior

El usuario aceptó continuar desde el estado actual con «uff perfecto, hay varios detalle pero se pueden corregir a futuro, prosigue con la siguiente etapa». Se registra aceptación operativa de E06/ARTE-V02 y autorización de E07, sin inventar prueba humana, nombre de revisor o detalles visuales no especificados. Estos últimos quedan diferidos en INCIDENCIAS_VISUALES.md.

## Resultado

Ancla H3 real se obtiene en S09, funciona al mantener o alternar y reutiliza los Ecos existentes. Una conexión, extensión acumulada máxima de cinco segundos por activación, coste personal 5 RES/s y terminales gratuitos. Daño, distancia, obstrucción y agotamiento rompen la conexión con aviso y salida de 0,5 s. Preferencia de modo persistente, pausa y limpieza de callbacks al cambiar sala.

S07–S12 incluyen Veya, pasos de Eco alimentados, puente permanente de Lyra, testimonio y mejora única de S11 y puerto permanente de S12. La mejora suma +20 PV y puede combinarse con S05 hasta 140. Se puede regresar al Refugio y a Veya; las señales de sus encargos quedan preparadas para E10 sin conceder LYRA_LISTA/VEYA_LISTA.

No se añadió natación, rebobinado, regiones ni enemigos nuevos. Guardián en S08 sigue en depuración para E08. S13–S18 conservan sus marcadores de jefes/finales futuros. La variante de datos E07 sustituye los cuatro marcadores viejos de Veya/H3/puente/testimonio por contenido real.

## Archivos principales

- scripts/anchor_controller.gd: extensión acotada, modos, coste y rotura.
- scripts/echo_controller.gd, echo_platform.gd y echo_settings.gd: integración y parámetros sobre el sistema existente; enlace/aviso visual.
- scripts/sector02.gd y scenes/e07_sector02.tscn: progresión E07, interacciones, modos, compatibilidad y arranque de revisión.
- resources/sector02.json: salas S07–S12 y puertos reales, conservando el resto del mapa.
- scripts/sector_room.gd: activación de H3 por progreso y construcción del puente persistente.
- scripts/map_v8.gd: admite la variante de datos/versionado E07; la escena E06 histórica se conserva.
- scripts/presentation/room_art.gd y scripts/sector_overlay.gd: suelo del puente, puntos de interacción, estado Ancla y diálogo legible.
- project.godot: escena principal, versión y acción G/cruceta arriba.
- tests/test_e07.gd: diez pruebas de comportamiento e interacción.
- tools/capture_e07.gd, verify_e07.ps1 y verify.ps1: evidencia, pruebas y exportación de la etapa actual.
- docs/E07_DISENO.md, ESTADO.md, INCIDENCIAS_VISUALES.md, README.md y tool_versions.json: estado, decisiones y revisión manual.
- entregas/Ecos-E07.exe y Probar-E07.cmd: paquete Windows y acceso de revisión aislado; directorio de entregas ignorado por Git.

El formato de campaña no se cambió. Se conserva user://campaign_e06_debug.json por compatibilidad con las partidas anteriores; los flags de depuración antiguos no conceden H3 real. Las pruebas usan user://tests/... y APPDATA aislado. No se borraron partidas ni archivos corruptos reales.

## Verificación ejecutada

Godot: 4.7.2.stable.official.ed1daf0bf. GUT: 9.7.1. Se enumeraron las herramientas disponibles de la sesión: no había MCP de Godot expuesto, por lo que se trabajó con archivos y el ejecutable registrado. No se actualizaron dependencias.

- Importación comprobada; sin errores en el log final E07_import.log.
- Regresión completa: **66/66 pruebas, 784 aserciones, once scripts**, sin fallos. Tiempo registrado: aproximadamente 81 s. Log E07_tests.log. Incluye las 56 pruebas anteriores y diez nuevas.
- Las pruebas nuevas ejercitan adquisición/persistencia de H3, rechazo del marcador simulado, entrada real de acciones para mantener/alternar, guardado de preferencia, una conexión, límite por activación, drenaje personal exacto, gracia de agotamiento, daño/distancia/obstrucción, pausa, limpieza de señales, puente/collider al cargar, mejora única y reportes narrativos sin finales adelantados.
- Recorrido físico a cero de energía: saltos y materialización de Ecos en S08, S09, S10 y S11, ida y vuelta desde los apoyos físicos. No se usa teletransporte para atravesar esos huecos. Los enemigos se congelaron en esta prueba específica para aislar el recorrido; el combate permanece cubierto por regresión.
- Compatibilidad: un checkpoint de prueba de S12 con el viejo E06_DEBUG_H3 puede regresar sin recibir la habilidad ficticia.
- Render OpenGL real: ocho capturas, incluidas conversación con Veya, adquisición de H3, Ancla a cero RES, puente fijo, mejora, puerto y rotura por daño. Se inspeccionaron las capturas y se ajustó la legibilidad de etiquetas y aviso de caducidad. Log E07_render.log.
- Exportación Windows correcta: entregas/Ecos-E07.exe. Smoke del ejecutable: **E07_EXPORT_SECTOR: PASS**; comprueba adquisición, conexión gratuita, puente, mejora y recarga. Logs E07_export.log y E07_executable.log.
- Accesos exportados comprobados: --art-gallery abre galería sin campaña; --e07-review abre S07 con H1 preparada, H3 pendiente y partida aislada. Logs E07_gallery_export.log y E07_review_export.log.

La primera automatización de salto escogía algunos despegues demasiado alejados del borde. Se corrigió la ruta de la prueba usando apoyos físicos adecuados, manteniendo velocidad/gravedad/salto. También se ajustó el punto del capturador de S08 para respetar el alcance real de 80 px. Los intentos fallidos no se contabilizaron como resultados aprobados. Tras la regresión se ajustaron únicamente etiquetas/avisos visuales y el acceso de revisión; se volvieron a renderizar, exportar y ejecutar los smoke correspondientes.

## Comandos

```powershell
./tools/verify_e07.ps1 -Export -Render
```

Este script conserva logs y comprueba código de salida y presencia de errores. Las capturas y exportación requieren permisos de ejecución del motor/temporales en entornos restringidos. La ejecución completa inicial se detuvo al detectar la aserción del capturador fuera de alcance; después de corregirlo se ejecutaron captura y exportación finales por separado con los mismos comandos internos:

```powershell
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --path . --quit-after 900 -s tools/capture_e07.gd
& 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe' --headless --path . --export-release 'Windows Desktop' 'entregas/Ecos-E07.exe'
& './entregas/Ecos-E07.exe' --headless --quit-after 900 -- --e07-smoke
& './entregas/Ecos-E07.exe' --headless --quit-after 30 -- --art-gallery
& './entregas/Ecos-E07.exe' --headless --quit-after 30 -- --e07-review
```

Todos se ejecutaron con APPDATA apuntando a .tools/test-profile. Los hashes del paquete final están en E07_release.json.

## Próxima revisión humana

Abrir Probar-E07.cmd y seguir docs/E07_DISENO.md. Verificar comodidad de mantener/alternar, claridad de medio segundo de salida, puente al volver/cargar, +20 PV único, retorno a Veya/Lyra y acceso del puerto. Comprobar mando físico si está disponible.

No se declara una partida humana completa, validación física de mando, rendimiento sostenido ni cierre del pulido visual. No se aprobaron E07 o E08 por pasar pruebas. Registrar aceptación o incidencias de E07 antes de continuar.
