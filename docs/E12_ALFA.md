# E12 · Alfa y cierre del catálogo

Versión: **0.7.0-alpha**. El usuario comunicó «todo parece estar bien» y autorizó la siguiente etapa después de E11. Se registra su aceptación operativa de E11; no se inventan pruebas físicas ni personas revisoras adicionales. E12 se entrega pendiente de revisión humana. No se inicia E13.

## Contenido de esta alfa

Se conserva V8: una campaña de 18 salas, tres sectores, seis checkpoints, tres atajos, Ruptura y Ancla, tres enemigos, Centinela, Mara y Horizonte, tres encargos y tres finales. La campaña utiliza menú, pausa, mapa, diario, controles reasignables, audio y opciones de accesibilidad existentes. No se incorporan regiones, habilidades, enemigos ni sistemas del diseño extenso.

| Sala | Contenido revisado | Evidencia de recorrido |
|---|---|---|
| S01 Refugio | Orun, Lyra, descanso y regreso por atajo | Conversaciones y entrega de encargos |
| S02 Canal | Ecos alimentados y primer archivo | Cruce físico y recogida |
| S03 Taller abandonado | Encuentro, plataforma elevada y barrera del ramal | Acceso mediante cargado real con H1 |
| S04 Centinela | Combate, Ruptura y primer nodo | Victoria con ataques normales |
| S05 Registro cerrado | Registro de Orun y Vitalidad | Recogida y retorno por puerta |
| S06 Compuerta | Barrera, descanso y atajo al Refugio | Ruptura, uso y regreso |
| S07 Barrio de Veya | Veya y descanso | Encuentro y entrega del testimonio |
| S08 Mercado | Plataformas alimentadas y Guardián | Cruce físico y combate |
| S09 Regulador | Devorador, Ancla y segundo nodo | Cruce físico y adquisición |
| S10 Puente | Plataformas y reparación permanente | Ancla conectada a la consola |
| S11 Testimonio | Ramal, testimonio y Vitalidad | Ida, recogida y vuelta físicas |
| S12 Estación | Descanso, atajo y puerto de Asteria | Conexión de Ancla y apertura |
| S13 Laboratorio | Archivo N-0 y ensayo de descarga | Lectura y ensayo mediante Ancla real |
| S14 Mara | Dos fases, rendición y autorización | Victoria con ataques normales; permanece viva |
| S15 Archivo final | Recapitulación y posibilidad de regresar | Consulta y salida |
| S16 Antesala | Descanso, atajo y punto previo al jefe | Uso de atajo y preparación de intentos |
| S17 Horizonte | Dos fases y desactivación de defensas | Tres victorias físicas para repetir finales |
| S18 Cierre | Decisión segura y epílogos | Archivo, Olvido y Transformación; carga posterior |

## Correcciones de cierre

- N-0 y la recapitulación se muestran como terminales de lectura; el ensayo como un mecanismo con estado; el cierre como el núcleo. Se reutilizan recursos del equipo y dibujo de señales. Dejan de aparecer como puertas genéricas.
- El punto de conversación de Mara usa la figura del jefe real que permanece vivo; no dibuja otra figura ni una puerta encima.
- Las pistas de dos líneas caben dentro del panel inferior; se elimina la ayuda duplicada del diario en S13.
- Esc/B puede cerrar los diálogos aunque la acción de pausa se haya reasignado. Se añade regresión específica.
- `presentation_catalog.json` describe integraciones actuales y deja de presentar Veya, Mara, los finales y la interfaz como trabajo futuro.

## Sello de contenido

`docs/evidencias/E12_contenido_bloqueado.json` registra SHA256 de código, escenas, datos y recursos, junto con versión y estado pendiente de revisión. `python tools/audit_alpha.py --check` detecta archivos añadidos, eliminados o cambiados. No bloquea el editor ni modifica partidas. Se registra la base con `--freeze` solo después de revisar el cambio y repetir las comprobaciones afectadas; no se regenera silenciosamente durante la verificación.

Tras la aceptación humana de E12, las etapas siguientes se limitan a corregir y ajustar este catálogo. Añadir contenido exige una decisión expresa del equipo y una revisión del alcance. Las escenas antiguas y galerías se conservan como referencias; la entrada normal es `title_screen.tscn` y la campaña activa usa `final_campaign.json`. Ningún marcador simulado forma parte de las 18 salas activas.

No hay recortes nuevos en E12. Continúan las simplificaciones ya aceptadas: figuras de NPC con movimiento sutil, animaciones adaptadas de atlas existentes, módulos de escenario reutilizados y epílogos estáticos con texto. No se presentan como cinemáticas o animaciones corporales nuevas. Las 72 salas siguen fuera de V8.

## Evidencia y límites

El recorrido automatizado arranca una partida nueva y usa movimiento físico, saltos, cargados, curación, conexiones de Ancla e interacciones. No llama a cambio de sala para viajar, ni otorga objetos, flags, vida, energía o victorias. Las transiciones son las puertas, atajos, checkpoints y finales reales. El piloto invoca los mismos métodos de acción que el control del jugador, con entradas decididas por el guion; no es una persona jugando ni una simulación de mando físico.

Para acelerar la prueba usa 240 ticks por segundo y escala temporal 4, manteniendo pasos simulados de 1/60 s. El tiempo de ejecución del guion no mide la duración de una primera partida, ni FPS, ni dificultad humana. La duración objetivo de 60–90 minutos sigue pendiente de medición con jugadores.

Las capturas de las 18 salas y los epílogos se preparan con estados de revisión y cambios directos de sala. Solo documentan la presentación. La prueba del recorrido está en `E12_recorrido.log/json`, separada de esas capturas. Importar, capturar y pasar pruebas automáticas no sustituye las comprobaciones humanas restantes.

## Equipo y requisitos de prueba

Equipo usado: Windows 11 Pro, versión 10.0.26300; Intel Core i7-13700HX; aproximadamente 16 GiB de RAM; NVIDIA GeForce RTX 4070 Laptop GPU; Compatibility OpenGL 3.3. Ventana 960×540, mundo lógico 320×180. No representa un mínimo medido.

Perfil de equipo modesto que se propone probar en E14: Windows 10/11 de 64 bits, 4 GiB de RAM, gráficos con soporte completo de OpenGL 3.3, pantalla de al menos 960×540 y 250 MB libres para el ejecutable y los datos. Es una selección de prueba pendiente, no una garantía de rendimiento ni una compra recomendada. El soporte gráfico se contrasta con la [documentación oficial de requisitos de Godot](https://docs.godotengine.org/en/stable/about/system_requirements.html). La [referencia de Engine](https://docs.godotengine.org/en/stable/classes/class_engine.html) documenta ticks y escala temporal usados en el ensayo.

E14 deberá medir rendimiento y memoria, comprobar pantallas y establecer requisitos publicados a partir de resultados. La alfa no promete 60 FPS en equipos no probados.

## Revisión antes de aceptar

Abrir `entregas/Probar-Alfa.cmd` para usar datos nuevos separados, o `entregas/Ecos-Alfa.exe` para continuar la campaña normal. El lanzador separado crea otro perfil en cada arranque; comprobar persistencia entre sesiones con el ejecutable normal.

La distribución usa **EXE y PCK separados**, ambos necesarios en la misma carpeta y con el mismo nombre base. Windows bloqueó la exportación incrustada mediante Control de aplicaciones. Se cambió a la exportación estándar para conservar intacta la plantilla del motor y las tres comprobaciones directas del ejecutable pasaron. No se desactivaron controles de Windows ni se adquirieron certificados. El ZIP contiene ambos archivos. Formatos documentados en [Exportar para Windows](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_windows.html).

Revisar S13 y S18, la lectura de las pistas, los diálogos tras reasignar pausa, el mapa y el diario. Probar una partida nueva y la continuación; confirmar que el catálogo descrito corresponde al juego. Los defectos visuales concretos que se encuentren se registran en `INCIDENCIAS_VISUALES.md` con sala, pasos y captura.

Pendientes de verificación: partida humana completa, jugadores externos, mando físico, mezcla subjetiva, pantallas y equipos alternativos, medición de rendimiento y nombres/autoría del arte del equipo. Son revisiones y preparación de entrega E13–E15, no nuevas funciones jugables. No se atribuyen al usuario pruebas que no ha detallado. VIS-001 sigue abierto como observación no caracterizada; no se declara resuelto por estas correcciones.
