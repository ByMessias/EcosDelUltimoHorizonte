# E12 · Entrega de alfa 0.7.0

Fecha: 2026-12-06. Base Git: `3bfe23d`, con cambios locales anteriores conservados. Sin commit, push ni publicación. E11 aceptada operativamente por el usuario; E12 preparada y pendiente de revisión humana. E13 no iniciada.

## Objetivo y alcance

Se auditó V8 y se preparó la alfa de 18 salas, tres sectores, seis checkpoints, tres atajos, tres enemigos, tres encuentros mayores, dos mejoras de acceso, dos mejoras de vida, tres encargos y tres finales. Se conservan las reglas de combate y guardado. No se amplía el diseño ni se recorta contenido nuevo. Catálogo y criterios de revisión en `docs/E12_ALFA.md`.

Correcciones concretas: terminal N-0 y recapitulación con aspecto de lectura, ensayo con señal propia y núcleo de cierre diferenciado; punto de conversación de Mara sin puerta superpuesta; pistas dentro del HUD y ayuda del diario no duplicada; Esc/B cierra diálogos después de reasignar pausa. El catálogo visual deja de describir integraciones ya terminadas como tareas futuras.

## Archivos modificados o añadidos por E12

- `scripts/presentation/room_art.gd`: presentación específica de interacciones finales, sin colisiones ni progreso nuevos.
- `scripts/sector_overlay.gd`, `scripts/finale_overlay.gd`: ajuste de pistas y salida segura de diálogos.
- `resources/final_campaign.json`: se elimina solamente la mención duplicada del diario en la pista S13; se conserva la estructura previa del equipo.
- `resources/presentation_catalog.json`: estado real de Veya, Mara, finales e interfaz.
- `project.godot`, `scenes/ui/game_menu.tscn`: versión 0.7.0-alpha y etiqueta de alfa.
- `export_presets.cfg`: formato estándar EXE + PCK separado.
- `tools/audit_alpha.py`, `tools/test_audit_alpha.py`: auditoría de datos, referencias, inventario y sello SHA256; pruebas de rechazo de datos defectuosos.
- `tools/walkthrough_alpha.gd`: recorrido físico automatizado desde una campaña nueva.
- `tools/capture_alpha.gd`: 18 vistas de salas, tres epílogos y contacto general.
- `tools/verify_alpha.ps1`: cadena reproducible; valida errores, PCK y marcadores explícitos de éxito.
- `tests/test_alpha_presentation.gd`: dos regresiones de interfaz con comportamiento real.
- `README.md`, `tool_versions.json`, `docs/ESTADO.md`, `docs/INCIDENCIAS_VISUALES.md`, `docs/E12_ALFA.md`, `docs/CREDITOS_CONTENIDO.md`, `docs/LICENCIAS_GODOT.json` y evidencias E12.

Los archivos de E11 y el resto de los cambios que ya existían no se revirtieron ni se atribuyen íntegros a esta etapa. Se mantienen las versiones fijadas de motor, addon y dependencias. No se usó MCP para escribir sobre un editor abierto.

## Comprobaciones

| Caso | Resultado final | Evidencia |
|---|---|---|
| Auditoría estática y sello | PASS; 18 salas, 182 archivos inventariados, 19 WAV | E12_auditoria.json, E12_contenido_bloqueado.json, E12_catalogo.log |
| Pruebas negativas de auditoría | 6/6 correctas | E12_audit_tests.log |
| Importación | Sin errores | E12_import.log |
| Regresión GUT | 126/126 pruebas, 1.582 aserciones, 18 scripts; 110,262 s | E12_tests.log |
| Regresión específica de HUD y Esc | 2/2 correctas; 59 aserciones | E12_presentacion.log |
| Recorrido físico | PASS; 128 verificaciones; 18 salas y tres finales | E12_recorrido.log y E12_recorrido.json |
| Capturas OpenGL reales | 18 salas y tres epílogos; sin errores finales | E12_render.log, E12_S01–S18.png, E12_Final_*.png, E12_18_salas.png |
| Exportación Windows EXE + PCK | Correcta; EXE idéntico por SHA256 a plantilla fijada | E12_export.log y E12_release.json |
| Menú en ejecutable directo | MENU_EXPORT: PASS | E12_executable.log |
| Mapa/diario/controles en ejecutable directo | E11_EXPORT: PASS | E12_campaign_executable.log |
| Tres finales en ejecutable directo | E09_E10_EXPORT: PASS | E12_finales.log |
| ZIP extraído con nombres de distribución | MENU_EXPORT: PASS | E12_zip_arranque.log |
| Integridad del paquete | CRC correcto y hashes interiores coincidentes | E12_release.json |
| Espacios de Git | git diff --check sin errores; solo normalización de fin de línea | Comando ejecutado |

Cadena reproducible: `python tools/audit_alpha.py --freeze` registra una base para revisión; `./tools/verify_alpha.ps1 -Export -Render -Walkthrough` la verifica sin regenerarla silenciosamente. Regenerar el sello tras cambios requiere revisar y repetir las comprobaciones afectadas.

En esta sesión la cadena completa ejecutó catálogo, pruebas, recorrido, render y exportación; el primer arranque del EXE incrustado fue bloqueado por Windows. Tras los ajustes de cierre se repitieron la importación, las 126 pruebas y las capturas. Se cambió únicamente el formato de exportación a separado, se actualizó el sello y se repitieron exportación y los tres smoke directos, todos correctos. No se presenta aquella invocación interrumpida como una cadena íntegra que hubiera pasado. Se comprobó después el ZIP extraído y nuevamente `python tools/audit_alpha.py --check`.

El primer generador de contacto general necesitó convertir la imagen al mismo formato del lienzo; se corrigió y el render final no contiene errores. Los primeros intentos del piloto necesitaron rutas de salto y descenso correctas alrededor de plataformas sólidas: se ajustó el piloto, sin otorgarle progreso, vida ni daño especiales. Los logs finales conservan el recorrido completo correcto.

## Qué demuestra el recorrido

El piloto usa pasos físicos de 1/60 s, colisiones y las acciones normales de ataque/carga, curación, Eco e interacción. Entra por puertas y atajos, recoge los siete objetos únicos, abre dos barreras con Ruptura, completa los tres encargos y el ensayo de descarga, vence a Centinela y Mara y repite Horizonte para ver Archivo, Olvido y Transformación. Después carga la partida y comprueba historial de tres finales, vida máxima 140 y atajos conservados.

No llama a `change_room` para viajar, no usa estados preparados de revisión ni concede flags, objetos, victorias o recursos. No modifica el daño ni activa asistencia. El motor aplica las restauraciones normales de checkpoints y continuación. El guion sí decide las acciones mediante métodos del jugador: es automatización, no prueba humana ni mando físico. Se acelera a escala 4 y 240 ticks/s; eso conserva el paso simulado, pero no sirve para medir FPS, duración humana o dificultad. La pausa de los paneles se cierra automáticamente después de cada interacción para continuar la prueba.

Las capturas son otra comprobación: usan estados preparados y cambios directos de sala para revisar arte. Se inspeccionó el contacto de las 18 salas y vistas individuales de laboratorio, Mara, cierre y epílogo. No se confunde la galería con el recorrido físico.

## Bloqueo de Windows y solución de empaquetado

Control de aplicaciones de Windows impidió ejecutar el EXE con PCK incrustado, también al iniciarlo directamente con ejecución autorizada fuera del aislamiento. La firma consultada fue NotSigned; no se obtuvo un evento concreto que permita atribuir el bloqueo a una regla específica. No se desactivaron políticas, antivirus ni comprobaciones del sistema.

Se adoptó el formato estándar de exportación EXE y PCK separados, conservando intacta la plantilla del motor. Su SHA256 coincide con `.tools/templates/windows_release_x86_64.exe`. Con este formato Windows permitió la ejecución directa y pasaron los tres smoke. También arrancó el paquete extraído, con EXE y PCK renombrados conjuntamente para distribución. No se promete que todas las configuraciones de Windows lo acepten sin más pruebas. La firma de una distribución pública sigue siendo una decisión de E15 si el equipo la considera necesaria.

## Entregables y revisión

- `entregas/Ecos-Alfa.exe` + `entregas/Ecos-Alfa.pck`: ambos obligatorios, mismo directorio.
- `entregas/Probar-Alfa.cmd`: perfil nuevo de ensayo por arranque, separado de la campaña normal.
- `entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.7.0-Alfa-Windows.zip`: aproximadamente 49,3 MB; EXE, PCK, LEEME, créditos y avisos del motor.
- `E12_release.json`: tamaños y SHA256 de los cuatro artefactos.

Revisión rápida: abrir el lanzador, revisar las pistas y el menú; reasignar pausa a P y comprobar que Esc/B cierra diálogos; consultar mapa y diario. Revisar terminales de S13 y núcleo S18 en las capturas o durante campaña. La guía E12 incluye la lista completa y el equipo de prueba documentado.

Pendientes humanos: aceptación de E12, partida humana completa, participantes nuevos, mando físico, escucha de mezcla, otros equipos/pantallas y rendimiento. El mínimo publicado y los 60–90 minutos siguen sin validación humana. Nombres y permisos del arte del equipo se completan antes de publicación; no se inventan licencias ni autores. VIS-001 continúa sin caracterización concreta. No se conocen fallos críticos nuevos en las comprobaciones ejecutadas; ello no garantiza ausencia de errores no probados. E13–E15 quedan pendientes.
