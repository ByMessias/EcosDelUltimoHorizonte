# E14 · Candidato reproducible y rendimiento

0.8.0-rc1, 2026-12-06. Resultado técnico preparado para revisión humana. E13 aceptada operativamente por el usuario al solicitar continuar. No se atribuye una nueva sesión humana. E15 no iniciada.

## Fuente y cambios

Fuente exacta del ejecutable: `bce047153eee57c1efa512d64af2bb13dcb1cfbd`. Los informes se registran después, en otro commit que no cambia el juego. La etiqueta del candidato debe apuntar a la fuente exacta, aunque main incluya esos informes posteriores.

E14 mantiene las mecánicas de 0.7.1. Cambia la versión y la lectura de la etiqueta del menú; añade un perfil de medición y un ensayo activado solo por --e14-perf, herramientas de copia limpia, medición de memoria y verificación E14. No se añaden dependencias ni se actualizan motor o GUT. El banco sigue pospuesto.

Archivos: project.godot, tool_versions.json, scripts/ui/game_menu.gd, scripts/ui/title_screen.gd, scripts/final_campaign.gd, scripts/qa/performance_probe.gd, resources/performance_profile.json, tools/prepare_clean_candidate.py, tools/sample_process_memory.py, tools/verify_e14.ps1 y adaptación de auditoría/recorrido/capturas para evidencias E14 separadas. README, estado y guía documentan la entrega.

Se extrajo un git archive del commit exacto a una carpeta nueva, sin .godot, .tools, entregas ni perfiles previos. Únicos insumos externos: motor fijado, plantillas de igual versión copiadas byte a byte y biblioteca estándar de Python. Registro de hashes en E14_reconstruccion.json. Esto prueba reconstrucción funcional desde fuente limpia; no se ha comparado una segunda construcción binaria de otro equipo.

## Comprobaciones ejecutadas

| Caso | Resultado | Evidencia |
|---|---|---|
| Catálogo congelado | PASS; 187 archivos, 18 salas, 19 WAV | E14_catalogo.log / auditoria.json / contenido_bloqueado.json |
| Auditoría de datos inválidos | 6/6 | E14_audit_tests.log |
| Importación limpia | Sin errores | E14_import.log |
| GUT completo | 141/141; 1.675 aserciones; 114,153 s | E14_tests.log |
| Recorrido físico automático | 128 comprobaciones, 14.744 pasos; movimiento 150; tres finales y carga | E14_recorrido.log/json |
| Render real | Nueve vistas preparadas | E14_render.log y PNG |
| Exportación limpia | EXE + PCK; plantilla sin modificar | E14_export.log |
| Menú, campaña, entradas, finales nativos | Cuatro marcadores PASS | E14_executable / campaign_executable / input_executable / finales.log |
| Ensayo gráfico exportado | 18 casos completados; resoluciones reales coinciden | E14_performance.log/json |
| Memoria de proceso | 499 muestras; PID y ejecutable verificados | E14_memory.json |
| Paquete | CRC y hashes interiores coinciden; entradas nativas PASS desde ZIP extraído | E14_release.json / E14_zip_arranque.log |

Comandos: `python tools/prepare_clean_candidate.py bce047153eee57c1efa512d64af2bb13dcb1cfbd`; desde la copia `./tools/verify_e14.ps1 -Export -Render -Walkthrough`. Después, ejecutable de esa copia con `-- --e14-perf --e14-perf-output=RUTA_ABSOLUTA_JSON`, junto a `python tools/sample_process_memory.py RUNNING_JSON RESULT_JSON EXE`. Los perfiles APPDATA y user://tests de prueba están aislados; no se borran partidas normales. La primera lectura de memoria fue denegada por el aislamiento y se repitió con permiso del sistema; no se modificaron políticas de seguridad.

El recorrido es un piloto físico con escala 4 y 240 ticks, pasos equivalentes a 1/60 s; no mide tiempo humano ni dificultad. Las capturas se preparan aparte. Las entradas sintéticas no son un mando físico. Se revisaron visualmente las capturas del puerto abierto y Horizonte a 1920×1080; no se declara revisión humana completa del acabado.

## Rendimiento real de este equipo

Windows 10.0.26300, 13th Gen Intel(R) Core(TM) i7-13700HX, NVIDIA GeForce RTX 4070 Laptop GPU, OpenGL 3.3.0 NVIDIA 616.56, Godot 4.7.2 Compatibility. Escala temporal 1; física 60 ticks. Ventanas solicitadas y reales de 960×540 y 1920×1080; base lógica del proyecto de 320×180 con escalado canvas_items a la ventana. VSync desactivado solo en el ensayo. Ambas resoluciones usan la misma simulación y el mismo equipo.

Seis salas por configuración; un segundo de calentamiento y tres de muestra cada una. IA, audio, Ecos y efectos periódicos activos; jefes en fase 2, actor inmóvil e invulnerable. Se excluyen carga y transición. En estas escenas preparadas el objetivo de 60 FPS tiene margen; no constituye una garantía para la campaña completa ni requisitos mínimos para otros ordenadores.

| Configuración | Sala | FPS medios | p95 ms | Máximo ms | Fotogramas >33,333 ms |
|---|---|---:|---:|---:|---:|
| 960_uncapped | S01 | 1260.08 | 1.050 | 1.831 | 0 |
| 960_uncapped | S03 | 1199.62 | 1.081 | 2.150 | 0 |
| 960_uncapped | S08 | 1255.67 | 1.028 | 1.890 | 0 |
| 960_uncapped | S11 | 1171.41 | 1.118 | 1.805 | 0 |
| 960_uncapped | S14 | 1189.64 | 1.117 | 3.361 | 0 |
| 960_uncapped | S17 | 1106.28 | 1.345 | 3.327 | 0 |
| 1920_uncapped | S01 | 1291.07 | 0.988 | 1.667 | 0 |
| 1920_uncapped | S03 | 1204.42 | 1.052 | 1.883 | 0 |
| 1920_uncapped | S08 | 1260.96 | 1.017 | 2.058 | 0 |
| 1920_uncapped | S11 | 1187.79 | 1.084 | 1.903 | 0 |
| 1920_uncapped | S14 | 1197.46 | 1.089 | 1.913 | 0 |
| 1920_uncapped | S17 | 1190.17 | 1.103 | 1.706 | 0 |
| 960_60_reduced | S01 | 60.02 | 16.833 | 17.032 | 0 |
| 960_60_reduced | S03 | 60.01 | 16.873 | 17.078 | 0 |
| 960_60_reduced | S08 | 60.01 | 16.843 | 17.456 | 0 |
| 960_60_reduced | S11 | 60.01 | 16.838 | 17.208 | 0 |
| 960_60_reduced | S14 | 60.01 | 16.861 | 17.590 | 0 |
| 960_60_reduced | S17 | 60.01 | 16.854 | 16.982 | 0 |

En modo limitado a 60 FPS, superar ligeramente 16,667 ms por planificación del temporizador no equivale por sí solo a perder un fotograma. No hubo muestras >33,333 ms en los 18 casos. Las cifras altas sin límite son frecuencia del bucle de fotogramas; no son fotogramas únicos visibles en la pantalla. TIME_PROCESS y TIME_PHYSICS_PROCESS son monitores del motor, no tiempos GPU ni sustitutos del intervalo real entre frames; se conservan como diagnóstico.

Memoria residente máxima de vida del proceso: 296.88 MiB. Memoria privada máxima observada: 373.19 MiB. El muestreador empezó después del arranque por el permiso requerido y registró 50.1 s a intervalos aproximados de 100 ms. El pico residente de Windows incluye la vida anterior del proceso; el pico privado corresponde solo al intervalo observado. No se mide VRAM ni se demuestra ausencia de fugas con un ensayo corto. El monitor estático de Godot release no está disponible; no se interpreta su cero como consumo nulo.

Las capturas de S17 pertenecen a estados de benchmark preparados: se salta de sala, por lo que el objetivo narrativo puede seguir mostrando una tarea previa. No son evidencia de progreso legítimo; este se comprueba con el recorrido separado.

## Entrega y límites

Local: entregas/Ecos-RC1.exe y Ecos-RC1.pck; Probar-RC1.cmd crea perfil nuevo aislado. ZIP: entregas/Compartir/Ecos-del-Ultimo-Horizonte-0.8.0-RC1-Windows.zip. BUILDINFO.json conserva fuente exacta y hashes; incluye instrucciones, formulario, créditos y avisos del motor. EXE separado para conservar la plantilla que Windows permite ejecutar. Versiones anteriores conservadas. Binarios, cachés y perfiles fuera de Git.

No se identificaron fallos críticos o altos en las comprobaciones ejecutadas. Siguen pendientes: partida humana completa y valoración de propósito/velocidad/dificultad; mando físico; segundo ordenador; comodidad visual, mezcla subjetiva; nombres, autoría y permisos del material aportado para la distribución final. El usuario confirma que solo dispone de este equipo. No se transforman esas limitaciones en aprobaciones. Revisar E14_FORMULARIO.txt y registrar aceptación o correcciones antes de E15.
