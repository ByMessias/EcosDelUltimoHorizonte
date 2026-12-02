# Entrega conjunta E09 / E10

Fecha: **2026-11-25**. Versión **0.5.0-e09-e10**. Encargo autorizado por el usuario para ambas etapas, con aprobación de la base E08/ANIM-V01. Resultado implementado y pendiente de revisión humana; E11 no iniciada.

## Objetivo resuelto

La escena principal sustituye los marcadores de S13–S18 por revelación N-0, ensayo de descarga, Mara y Horizonte de dos fases, recapitulación, checkpoint previo, elección segura y tres epílogos. Los encargos de Orun, Lyra y Veya reconocen los objetos/reparaciones previos. El diario deriva los cuatro requisitos del progreso confirmado.

Mara se rinde y sigue viva. La derrota de Horizonte desactiva defensas y conserva el núcleo hasta la elección. Archivo y Olvido no exigen los encargos; Transformación requiere los cuatro flags y conserva su coste narrativo. La victoria, decisión, epílogo e instantánea de S16 tienen estados persistentes; continuar conserva los finales vistos y restaura el progreso previo de S16.

Diseño, parámetros y recorrido manual: [E09_E10_DISENO.md](../E09_E10_DISENO.md). Las cifras no fijadas en V8 se identifican allí como decisiones de implementación.

## Archivos cambiados

| Parte | Archivos |
|---|---|
| Campaña nueva | `scenes/e09_e10_campaign.tscn`, `scenes/e09_e10_review.tscn`, `scripts/final_campaign.gd`, `resources/final_campaign.json` |
| Jefes | `scripts/final_boss.gd`, `scripts/final_boss_settings.gd`, `resources/mara_settings.tres`, `resources/horizonte_settings.tres` |
| Requisitos y presentación de finales | `scripts/ending_rules.gd`, `scripts/finale_overlay.gd`, `resources/endings.json` |
| Persistencia | `scripts/finale_progress.gd`, `scripts/save_store.gd` |
| Integración en base | `scripts/sector01.gd` permite seleccionar la clase de progreso; `sector03.gd` conserva el archivo de salas de la variante final; `echo_controller.gd` acepta zonas temporales de supresión |
| Configuración | `project.godot`: versión, escena principal y J/abajo para diario; `tool_versions.json`: estado de la entrega, sin cambios de herramientas |
| Pruebas y reproducción | `tests/test_e09_e10_progress.gd`, `tests/test_e09_e10_campaign.gd`, `tools/verify_final.ps1`, `tools/capture_final.gd` |
| Documentación | `README.md`, `docs/ESTADO.md`, `docs/E09_E10_DISENO.md` y estas evidencias |
| Entregables | `entregas/Ecos-E09-E10.exe`, `Probar-E09-E10.cmd`, `Probar-Finales.cmd` |

Godot genera los UID de los scripts nuevos. No se actualizan motor, GUT ni dependencias. Las fuentes de arte del equipo y los ejecutables anteriores se conservan. Trabajo en main, sin commit ni cambios voluntarios en el índice preexistente.

## Comandos y resultados

Comando final ejecutado: **`./tools/verify_final.ps1 -Export -Render`**. El script dirige APPDATA al perfil aislado `.tools/test-profile`; las pruebas crean archivos nuevos bajo `user://tests/` y no borran campañas reales.

| Comprobación | Resultado | Evidencia |
|---|---|---|
| Importación Godot 4.7.2 | Pasa | `E09_E10_import.log` |
| Regresión GUT 9.7.1 | **104/104 pruebas, 1.349 aserciones, 15 scripts; 106,593 s** | `E09_E10_tests.log` |
| Capturas reales OpenGL | **17 vistas** generadas | `E09_E10_render.log`, archivos `E09_E10_*.png` |
| Exportación Windows Desktop | Pasa | `E09_E10_export.log` |
| Ejecución del binario | **E09_E10_EXPORT: PASS** | `E09_E10_executable.log` |
| Acceso de revisión E09/E10 | S13 con H1/H3 y archivo aislado | `E09_E10_review_exportado.log` |
| Acceso de revisión de finales | S16 con requisitos preparados y Horizonte pendiente | `E09_E10_ending_exportado.log` |
| MCP | Ruta correcta, arranque y cierre del proceso sin advertencias ni errores tras corrección | `E09_E10_MCP.json` |
| Formato | `git diff --check` pasa; solo avisos del entorno sobre normalización LF/CRLF | Comprobación de cierre |

El binario comprueba por API las dos fases de Mara y su rendición, repite Horizonte para Archivo/Olvido/Transformación, y verifica vuelta a S16, ausencia de la victoria de Horizonte en la instantánea restaurada y tres finales vistos. Usa daño de prueba alto para comprobar el bloqueo de fase; no demuestra equilibrio del combate normal ni una partida humana completa.

Las diecinueve pruebas nuevas cubren:

- Las dieciséis combinaciones de requisitos, opciones siempre disponibles y rechazo de Transformación incompleta.
- Recarga tras victoria y tras elección, repetición de epílogo, continuación e historial sin duplicados.
- Escrituras fallidas sin confirmar victorias/elecciones ni descartar estado.
- Migración desde schema 1, copia previa preservada, eliminación de marcadores de depuración y rechazo de instantáneas recursivas.
- Recuperación de una principal corrupta desde la copia anterior y conservación del archivo válido al rechazar datos.
- Independencia de requisitos respecto a flags ajenos de ayuda/tono.
- Tres encargos con objetos/reparaciones anteriores a su diálogo, repetición y persistencia.
- Revelación y ensayo mediante un Ancla alimentada real con Resonancia cero.
- Puertas reales que rechazan los viejos marcadores, fases no saltables, rendición persistente y reintento de Mara.
- Aviso sin daño, objetivos que dejan de seguir, zona segura, barrido saltable y un solo golpe por patrón.
- Supresión que conserva temporalmente el apoyo y no elimina suelo físico.
- Consulta de ataque real de Nero contra el cuerpo del jefe: cargado de 25, recompensa única y rechazo de golpes durante transición.
- Escena completa cargada en S18 para decisión/epílogo, pausa del diario y botones de textos largos dentro de la pantalla de 320×180.

Se conserva la regresión de los cruces físicos de etapas anteriores, incluidos los recorridos con Resonancia cero. En el último sector se prueban sus nuevas interacciones y amenazas; las capturas y comprobaciones por API no se describen como un recorrido humano íntegro de S01 a S18.

## Revisión visual ejecutada

Se inspeccionaron capturas de origen, ensayo, campo y fase de Mara, combinación de Horizonte, decisión incompleta/completa, diario, confirmación y los tres epílogos. La primera composición reveló transparencia del HUD y un desbordamiento inicial con títulos largos; se corrigieron con fondo modal opaco y ajuste tras la autocomposición. Una prueba adicional comprueba que los botones permanezcan dentro del viewport.

Capturas principales:

- `E09_E10_Origen.png`, `E09_E10_Descarga.png`.
- `E09_E10_Mara_aviso.png`, `E09_E10_Mara_campo.png`, `E09_E10_Mara_fase2.png`, `E09_E10_Mara_viva.png`.
- `E09_E10_Horizonte_aviso.png`, `E09_E10_Horizonte_fase2.png`.
- `E09_E10_Decision_incompleta.png`, `E09_E10_Decision_completa.png`, `E09_E10_Diario.png`, `E09_E10_Confirmacion.png`.
- `E09_E10_ARCHIVO.png`, `E09_E10_OLVIDO.png`, `E09_E10_TRANSFORMACION.png`.

Las capturas se generaron con el ejecutable de Godot; la entrada y física automatizadas se ejercitaron con GUT. No se atribuye al MCP captura de imágenes ni simulación de mando. El puente se comprobó contra `C:/Users/ByMessias/Downloads/EcosDelUltimoHorizonte` y se detuvo únicamente el proceso iniciado para esta revisión.

## Revisión manual siguiente

Abrir `entregas/Probar-E09-E10.cmd`, leer N-0, ensayar con Ancla y jugar ambos jefes. Volver por los atajos para completar los tres encargos y contrastar el diario. `entregas/Probar-Finales.cmd` permite probar desde S16 con los cuatro requisitos listos, sin conceder la victoria de Horizonte. Ambos accesos crean archivos aislados nuevos en cada arranque.

Para revisar cerrar y volver a abrir una campaña concreta, usar `entregas/Ecos-E09-E10.exe` sin argumentos. Al confirmar una opción se guarda el epílogo; S16 restaura la instantánea previa y conserva el historial. El guardado anterior a migrar permanece en `.schema1`; los ejecutables antiguos no interpretan schema 2.

Pendiente de revisión humana: dificultad y ritmo de jefes, comodidad/lectura con mando físico, recorrido completo y consistencia narrativa del equipo. No se han medido duración final ni rendimiento objetivo. E11 aún debe cerrar menú general, mapa, audio y opciones persistentes; E12–E15 conservan sus tareas de QA y entrega. No quedan errores automáticos conocidos en esta entrega. E09/E10 quedan implementadas y pendientes de revisión del resultado.

Hashes y tamaños de los tres entregables: `E09_E10_release.json`.
