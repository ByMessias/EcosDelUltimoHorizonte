# E13 · Iteración de corrección 0.7.1-qa

Fecha: 2026-12-06. Base: `e614179` (alfa 0.7.0 publicada). E12 aceptada como base por el usuario. E13 en curso: correcciones técnicas verificadas y nueva prueba humana pendiente. No se inicia E14.

## Evidencia recibida

El usuario informa que no funciona entrar desde S12 a S13; faltan propósito y orientación; el movimiento normal es demasiado rápido; se evitan enemigos saltando y faltan obstáculos y dificultad. Propone mejoras mediante recursos. Después aclara la puerta exacta y elige probar primero los ajustes de E13, posponiendo el banco resonante.

Se registra una fuente de comentarios, no una ronda de tres a cinco jugadores. No se atribuye una partida a la amiga ni se inventan participantes, tiempos o dispositivos. Detalles y formulario en E13_PRUEBAS.md y E13_FORMULARIO.txt; registro en docs/qa/E13_SESIONES.json.

## Fallos reproducidos y arreglos

| ID | Fuente / gravedad | Reproducción | Corrección y resultado |
|---|---|---|---|
| E13-01 | Usuario / alta | Con H3 y Ancla válida, situarse sobre el Eco de S12 a x550/y107. El puerto en y144 queda fuera de los 28 px de interacción; no abre el acceso a S13. | Alcance por mecanismo 28 horizontal/52 vertical, también en ensayo S13. Prueba de conexión real, interacción, apertura y entrada a S13 correcta. |
| E13-02 | Usuario / media | Pulsar F ante la puerta bloqueada de S12: el mensaje del requisito se sustituye inmediatamente por la etiqueta de puerta. | Aviso visible cinco segundos; se limpia al resolver o cambiar de sala. Prueba de HUD y capturas correctas. |
| E13-03 | Codex / media | Asignar C a salto; C conserva carga de checkpoint, ejecutando ambas acciones. | Carga incluida en controles y conflictos. Se puede cambiar a H y usar C para saltar; prueba con evento real del motor y salto físico correcta. Perfiles anteriores con duplicados se recuperan sin sobrescribirlos al leer. |
| E13-04 | Codex / media | Cerrar mapa/diario con su misma tecla, o conversación con F; el sondeo físico puede volver a abrirlo tras consumir la entrada de cierre. | Campaña procesa estas acciones mediante eventos no manejados por UI. Pruebas de apertura/cierre, pausa de Mara y reanudación correctas. |

Los fallos anteriores a la corrección se conservan en E13_reproduccion.log y E13_reproduccion_feedback.log. Los nuevos tests comprueban comportamiento, persistencia, compatibilidad y eventos; no solo valores constantes.

## Ajustes pedidos por el usuario

Presentación inicial de Nero y su primer objetivo al seleccionar Nueva partida; objetivo visible y derivado del progreso, sin duplicarlo en otro estado. Perfil activo a 150 px/s frente a 180 previos; se mantienen salto, gravedad, esquiva, daño y vida. Datos en campaign_movement.tres y journey_guidance.json.

Mercado: resolver el encuentro habilita su salida. Testimonio: resolver el encuentro habilita la recompensa. Se guardan una sola vez; las partidas anteriores con H3 o Testimonio conservan sus accesos/recompensa. Se añaden dos obstáculos bajos. No hay nuevos arquetipos, regiones, moneda o armas; el banco queda únicamente propuesto y pospuesto por el usuario. ALCANCE_V8 registra estos ajustes solicitados.

## Archivos y verificación

Cambios principales: final_campaign.gd, sector01.gd, sector_overlay.gd, presentation/hud_art.gd, ui/game_menu.gd, ui/input_bindings.gd, ui/journey_goal.gd, ui/title_screen.gd, datos de final_campaign.json, campaign_movement.tres y journey_guidance.json. Se añaden tests/test_e13_regressions.gd, tests/test_e13_player_feedback.gd y el smoke nativo ui/e13_smoke.gd. Herramientas: capture_e13.gd, verify_e13.ps1 y separación de sellos/recorridos E12/E13. Se preservan versiones del motor, GUT y dependencias.

| Comprobación | Resultado final | Evidencia |
|---|---|---|
| Auditoría de catálogo | PASS; 18 salas, 185 archivos, 19 WAV | E13_catalogo.log, E13_auditoria.json, E13_contenido_bloqueado.json |
| Auditoría con datos inválidos | 6/6 correctas | E13_audit_tests.log |
| Importación | Sin errores | E13_import.log |
| GUT completo | 141/141 tests; 1.675 aserciones; 20 scripts; 115,034 s | E13_tests.log |
| Puerto con entrada mantenida desde cero | 8/8 casos del archivo de feedback; 45 aserciones | E13_ancla_entrada.log |
| Recorrido físico actualizado | PASS; 128 verificaciones, 14.744 pasos físicos, velocidad 150; tres finales y carga | E13_recorrido.log/json |
| Render real | Nueve vistas; puerto sobre Eco y cierre de mapa/diario correctos | E13_render.log y E13_*.png |
| Exportación Windows | EXE + PCK correctos | E13_export.log |
| Menú / campaña / entradas / finales en ejecutable | MENU_EXPORT, E11_EXPORT, E13_EXPORT y E09_E10_EXPORT: PASS | E13_executable.log, E13_campaign_executable.log, E13_input_executable.log, E13_finales.log |

Comandos finales: `python tools/audit_alpha.py --freeze --stage E13`; `./tools/verify_e13.ps1 -Export -Render`; recorrido aparte con `Godot --headless --path . -s tools/walkthrough_alpha.gd -- --e13-route`. La cadena también admite -Walkthrough. Se conserva el sello E12 y se registra una derivación para las correcciones; no se oculta que cambió el código. La evidencia histórica E12 se mantiene en sus archivos originales.

Las escenas históricas de movimiento conservan su perfil original y sus regresiones. El recorrido de campaña activa se ejecutó explícitamente a 150 px/s. Al disminuir velocidad, el piloto necesitó coordinar saltos adicionales y alinearse verticalmente con enemigos en obstáculos; se corrigió el piloto, sin aumentar el daño ni otorgarle vida, energía, objetos o victorias. Se cura usando la habilidad normal cuando las condiciones lo permiten. Las restauraciones son las de checkpoints y finales reales. Las nuevas resoluciones del Mercado y Testimonio están presentes en el progreso guardado del recorrido.

El piloto acelera a escala 4/240 ticks manteniendo pasos de 1/60 s. Es prueba de avance físico, no una medida de duración humana o dificultad. Los eventos de teclado sintéticos de los tests desactivan acumulación durante el ensayo para controlar su entrega; no se atribuye prueba física de mando. Los smoke de entradas se despachan después de terminar _ready para comprobar nodos ya activos. Capturas preparadas son evidencia visual separada del recorrido.

Todas las pruebas usan user://tests y/o APPDATA bajo .tools/test-profile. Se conservan partidas normales. No se modifican políticas de seguridad de Windows. El ejecutable usa la plantilla original sin PCK incrustado; ambos archivos van juntos.

## Entrega y revisión necesaria

Ejecutable local: entregas/Ecos-Pruebas-E13.exe junto a Ecos-Pruebas-E13.pck. Lanzador nuevo aislado: entregas/Probar-E13.cmd. ZIP: entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.7.1-Pruebas-Windows.zip, aproximadamente 49,4 MB, con instrucciones y formulario. Hashes en E13_release.json. Las entregas anteriores se conservan.

Repetir con la partida del usuario el acceso S12→S13. Probar Nueva partida con el perfil aislado para valorar propósito, velocidad y encuentros. Registrar respuesta en E13_FORMULARIO.txt. Se necesita confirmar comprensión, sensación de dificultad y velocidad, mando físico y mezcla. No hay una aprobación humana de estas correcciones ni de una beta final; quedan pendientes de retest. Las demás sesiones sugeridas siguen sin participantes confirmados. La propuesta del banco no cuenta como función entregada.

El ZIP extraído también superó E13_EXPORT: PASS en E13_zip_arranque.log. El candidato se distribuye como Release preliminar en el repositorio público previamente autorizado para compartir pruebas; no se cambia la aprobación de E13 ni se inicia E14.

Para conservar evidencias legibles en Git se eliminaron códigos de color ANSI y espacios finales de los registros E13, sin cambiar sus mensajes ni resultados.
