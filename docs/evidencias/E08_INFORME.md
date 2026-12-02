# E08 — tres enemigos y adaptación visual

Fecha: 2026-10-27. Versión: **0.4.0-e08**. E08 entregada para revisión humana; E09 no iniciada. Sin commit; índice de Git previo conservado.

## Autorización y resultado

El usuario indica «sigue con la siguiente etapa» después de la entrega E07. Se registra aceptación de E07 para continuar y autorización de E08, sin atribuir pruebas humanas u observaciones que no comunicó.

Se integraron Guardián y Devorador junto al Acechador existente. El primero tiene defensa frontal, espalda vulnerable, estocada anunciada y rotura con H1. El segundo anuncia drenaje, comprueba alcance/visibilidad, pierde conexión al recibir un golpe, esquivar o alejarse y tiene golpe cercano separado. Se conectaron presentación, colisiones, reacción de daño y muerte usando recursos del equipo y complementos ya preparados en ARTE-V02.

S08 introduce un Guardián y elimina su marcador simulado; S09/S10 introducen Devorador; S11 mezcla ambos. Máximo dos enemigos por encuentro de esas salas. Se conserva el mapa de 18 salas, Ancla, mejoras, atajos, checkpoints, formato de guardado y controles anteriores. Las escenas/datos históricos de E06/E07 permanecen para regresión.

## Archivos

- scripts/encounter_settings.gd, encounter_enemy.gd, guardian.gd y devorador.gd: parámetros, lógica compartida y reglas de cada arquetipo.
- resources/guardian_settings.tres y devorador_settings.tres: vida, alcance, tiempos, drenaje y color ajustables.
- scripts/sector03.gd, resources/sector03.json, scenes/e08_enemies.tscn y e08_review.tscn: variante de campaña y revisión aislada.
- scripts/sector_room.gd: construcción de los tres tipos y metadatos estables de encuentro, manteniendo la lista de enemigos existente.
- scripts/nero_combat.gd: transmite el atacante a receive_attack cuando el objetivo lo admite, conservando receive_hit para los demás objetivos y la recompensa solo por golpe aceptado.
- scripts/sector02.gd: admite la variante sin imponer sus rutas/versionado históricos.
- scripts/presentation/actor_art.gd, death_art.gd, gallery.gd y room_art.gd: defensa visible, barras, prioridad de daño, piezas en muerte, estado de galería y corrección de advertencia de división.
- resources/presentation_catalog.json: Guardián/Devorador pasan de recursos reservados a integrados.
- project.godot: versión y escena principal. tools/verify.ps1: etapa actual E08.
- tests/test_e08.gd: doce pruebas nuevas; tools/capture_e08.gd y verify_e08.ps1: captura/verificación/exportación.
- docs/E08_DISENO.md, ESTADO.md, README.md y tool_versions.json: reglas, decisiones y estado. No se actualizaron motor ni addons.
- entregas/Ecos-E08.exe y Probar-E08.cmd: paquete Windows y acceso de revisión. Hashes en E08_release.json.

## Pruebas ejecutadas

Godot 4.7.2.stable.official.ed1daf0bf; GUT 9.7.1. APPDATA aislado en .tools/test-profile y campañas bajo user://tests/... para CLI. Las escenas de revisión también fijan partida y preferencias de prueba antes de cargar el sector.

**Regresión completa: 78/78 tests, 889 aserciones, doce scripts, aproximadamente 91 s.** Log E08_tests.log. Incluye las 66 pruebas anteriores y doce nuevas. La ejecución específica de E08 dio 12/12 y 105 aserciones en E08_pruebas.log.

Las pruebas nuevas comprueban:

- Ataques reales de Nero sobre cuerpos físicos: bloqueo frontal sin daño/energía, espalda vulnerable y cargado sin/con H1; golpes frontales tras romper defensa.
- Aviso antes del impacto, orientación fija durante estocada, recuperación y un impacto por ataque aun eliminando la gracia de invulnerabilidad en la prueba.
- Guardia que se detiene al borde y golpe que no atraviesa una pared.
- Aviso de drenaje sin consumo, 15 RES/s, tope de duración, suelo de cero y ausencia de daño de salud por el vínculo.
- Corte por muro añadido durante la canalización, distancia y esquiva; interrupción con un golpe básico real y pose de daño.
- Golpe cercano de daño 8 una vez por ataque y sin drenaje simultáneo.
- Muerte común sin cambios en progreso, colisión eliminada y defensa/vida reconstruidas al reaparecer.
- Catálogo de exactamente tres arquetipos, IDs nuevos únicos, límite de combinación, texturas presentes y eliminación del marcador de Guardián.
- Cruce físico con Ancla alimentada a RES cero durante drenaje activo; se mantuvo la conexión y se llegó a suelo físico. Un Ancla personal pierde conexión con la salida de 0,5 s si el drenaje agota su energía.

## Importación, render y ejecutable

Comando completo ejecutado:

```powershell
./tools/verify_e08.ps1 -Export -Render
```

Importación sin errores; diez vistas reales de Godot para bloqueo, rotura, espalda, aviso/estocada, aviso/vínculo, pared, encuentro mixto y Ancla a cero. Se inspeccionaron las diez capturas, con especial comparación entre drenaje coral y conexión cian. Logs E08_import.log y E08_render.log; imágenes E08_*.png.

El muro de oclusión se añade únicamente en la instancia aislada del capturador, con su dibujo correspondiente; no se guardó en la geometría de la campaña. Algunos estados se mantienen para capturar señales, por lo que esas imágenes no acreditan una partida humana completa ni una medida de FPS.

Exportación Windows final completada. Ejecutable: entregas/Ecos-E08.exe. El smoke exportado acredita **E08_EXPORT_ENEMIES: PASS**: defensa, H1, drenaje, interrupción, conexión alimentada y carga de encuentros. Se probaron además --art-gallery y --e08-review; este último registra E08_REVIEW_READY en S08 con H1/H3 preparadas y campaña aislada. Logs E08_export.log, E08_executable.log, E08_gallery_export.log y E08_review_export.log.

El verificador comprueba código de salida y mensajes de error, no solo presencia de una ventana. Las advertencias iniciales detectadas por el motor se corrigieron: división entera intencional en terreno y ramas int/float de una expresión visual. También se invalidan los dibujos al bloquear/recibir daño para no conservar un destello antiguo al congelar una captura.

## Puente MCP comprobado

Se enumeraron sus herramientas y get_project_info confirmó ruta C:/Users/ByMessias/Downloads/EcosDelUltimoHorizonte y versión 4.7.2 antes de operar. No había proceso activo administrado por ese puente. Se ejecutó únicamente la nueva scenes/e08_review.tscn, que fija partidas aisladas, se leyó get_debug_output y se detuvo ese proceso propio con stop_project.

La segunda comprobación, después de corregir las advertencias, terminó con lista de errores vacía y E08_REVIEW_READY en la salida final. Evidencia: E08_MCP.json. No se atribuyen al MCP capturas o simulación de controles: las primeras provienen del capturador por CLI y los controles/recorridos automatizados de GUT/GDScript.

## Revisión pendiente

Probar Probar-E08.cmd y seguir E08_DISENO.md: comparar frente/espalda, romper el escudo, interrumpir vínculo, revisar alcance/anticipación y jugar el encuentro mixto. El ejecutable normal conserva la campaña anterior; la revisión es otra partida.

No hay errores conocidos de ejecución en las verificaciones finales. Balance con jugadores, comodidad con mando físico, rendimiento sostenido y pulido visual necesitan revisión humana. El drenaje de 15/s y demás tiempos son parámetros iniciales documentados, no valores equilibrados por una prueba humana. Los detalles visuales previamente diferidos siguen abiertos. No se aprueba E08 ni se inicia E09 automáticamente por los tests.
