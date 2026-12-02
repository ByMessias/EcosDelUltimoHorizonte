# E09 y E10 — campaña y desenlaces

Entrega conjunta **0.5.0-e09-e10**, 25 de noviembre de 2026. Autoriza el usuario: «vamos a seguir con la etapas 09 y 10 a la vez» y «todos lo que necesite aprovacion esta positivo». E08 y ANIM-V01 se aceptan como base para continuar. Esta entrega queda pendiente de revisión del resultado; E11 no se inicia.

## Alcance implementado

El alcance obligatorio procede de ALCANCE_V8.md y las fichas E09/E10: 18 salas, tres familias, dos jefes de dos fases, tres encargos, ensayo de descarga, tres finales, diario y recuperación del cierre. Se conserva el movimiento, combate, Ecos, Ancla y presentación de las etapas anteriores.

La escena principal es `scenes/e09_e10_campaign.tscn`. Usa `resources/final_campaign.json`, una variante de los datos anteriores que conserva S01–S12 y sustituye los marcadores provisionales del último sector. Las escenas históricas continúan disponibles. No hay nuevas regiones, moneda ni habilidades del diseño extenso.

| Sala | Contenido y acceso |
|---|---|
| S13 Laboratorio | Archivo N-0 en x250; ensayo de descarga en x390 con Eco alimentado x360. Lee el origen, activa el Eco, conecta Ancla y pulsa F/Y. No cuesta Resonancia personal. El ensayo habilita S14. |
| S14 Mara | Combate de dos fases sobre suelo físico continuo. Se puede regresar a S13. Al ganar, Mara se rinde, permanece visible y se puede hablar con ella. Su autorización abre S15. |
| S15 Archivo final | Recapitulación mediante el diario; paso de ida y vuelta a S14/S16. Nunca bloquea regresar a preparar encargos. |
| S16 Antesala | Checkpoint y atajo a S12. Entrar en S17 requiere Mara y ensayo; guarda la instantánea previa de S16 con el progreso confirmado. |
| S17 Horizonte | Dos fases; defensas desactivadas al vencer, núcleo intacto. Dos apoyos alimentados opcionales. La victoria guarda la decisión y lleva al estado seguro de S18. |
| S18 Cierre | Sin enemigos ni temporizadores de combate durante la elección. Tres opciones con costes, confirmación y epílogos. Volver a preparar restaura S16 y exige repetir Horizonte. |

S13–S18 conservan suelo físico de extremo a extremo. Sus Ecos son opcionales para el combate o terminales alimentados para el ensayo. No hay puerta obligatoria dependiente de una cantidad agotable de Resonancia.

## Jefes y decisiones de implementación

V8 fija Mara en 500 PV, Horizonte en 700 PV, dos fases y patrones acotados. El cambio al 50 %, los daños y tiempos siguientes son decisiones de implementación ajustables, no nuevos requisitos atribuidos al documento original.

| Parámetro | Mara | Horizonte |
|---|---:|---:|
| Vida | 500 | 700 |
| Daño por ataque aceptado | 12 | 14 |
| Aviso antes del ataque | 0,85 s | 0,95 s |
| Ataque breve | 0,22 s | 0,22 s |
| Recuperación fase 1 | 1,15 s | 1,25 s |
| Recuperación fase 2 | 1,65 s | 1,80 s |
| Transición de fase protegida | 1,20 s | 1,20 s |

Recursos: `resources/mara_settings.tres` y `resources/horizonte_settings.tres`. Componente: `scripts/final_boss.gd` y presentación reutilizada de `boss_art.gd`.

**Mara:** alterna sondas y campo de supresión. Las sondas fijan columnas de 32 px antes de activarse; moverse durante el aviso permite evitarlas. La fase dos añade una columna y prolonga la secuencia breve a 0,52 s, seguida de una pausa mayor. El campo anunciado ocupa 96 px de anchura durante 1,4 s; queda suelo físico fuera de él. Impide activar Ecos dentro del campo y da 0,5 s de salida a los activos antes de extinguirlos. No drena arbitrariamente la Resonancia.

**Horizonte:** alterna barrido bajo, sondas y recuerdo de un apoyo alimentado. El barrido se salta; los apoyos son una alternativa. La fase dos combina el barrido con una columna fijada durante el aviso, permitiendo saltar con desplazamiento lateral. No exige Reflejo ni Forma Resonante. El cambio no añade un tercer sistema de habilidades.

Los ataques solo dañan en su ventana activa, como máximo una vez por patrón aceptado. La fase no puede saltarse con un golpe grande: el daño que cruza la mitad deja al jefe en esa mitad y abre la transición protegida. Mara puede aproximarse durante la recuperación; Horizonte permanece en su núcleo. Las zonas anunciadas no persiguen al jugador después de fijarse.

Los recursos de presentación muestran nombre, fase, barra, zonas y transición. Vencer no dispara una animación de muerte: Mara permanece viva y Horizonte queda inactivo. La victoria se confirma en disco antes de retirar sus defensas. Si falla el guardado, el jefe no concede la victoria.

Morir contra Mara permite reintentar desde la entrada de su arena, con vida, fase y ataques reiniciados, sin añadir un séptimo checkpoint persistente. Cerrar normalmente antes de ganar vuelve al checkpoint guardado. Horizonte tiene el checkpoint S16 inmediatamente antes del combate.

## Encargos y revelación

| Requisito de Transformación | Cómo se obtiene |
|---|---|
| ORUN_LISTO | Recuperar S05_ORUN_RECORD y hablar con Orun en S01. Prepara aislamiento y compatibilidad eléctrica; reconoce su responsabilidad y años de suspensión. |
| LYRA_LISTA | Fijar el puente físico de S10 mediante Ancla y hablar con Lyra en S01. Prepara el trazado por canales y disipadores reales. |
| VEYA_LISTA | Recuperar S11_TESTIMONY y hablar con Veya en S07. Graba un relato ordinario y autoriza exportarlo; no crea una copia consciente. |
| DESCARGA_PROBADA | Leer N-0 y ensayar realmente con un Ancla alimentada en S13. Informa del coste de perder la interfaz antes de la elección. |

Se reconocen objetos recogidos antes de hablar y el puente reparado antes de informar. Repetir diálogos no duplica objetos ni mejoras. Los flags intermedios de E07 permanecen compatibles, pero no sustituyen por sí solos el cierre del encargo. No hay porcentaje oculto de coleccionables ni respuesta de tono que bloquee un desenlace.

La revelación distingue memoria biológica de identidad indexable: «MEMORIA: VACÍA» describía la creación de Nero. Sus dos años posteriores y su oficio no se borran. La prueba es local y reversible; Transformación destruye la interfaz a escala global, no el cuerpo ni la memoria biológica.

J o abajo de cruceta abre el diario. Muestra los cuatro requisitos desde el progreso real y pausa el juego. Los paneles tienen desplazamiento de texto para conservar la lectura y botones dentro de 320×180; se navegan con foco de interfaz, teclado/mando y rueda de ratón. La revisión física de mando queda pendiente.

## Tres finales

Los costes y epílogos están en `resources/endings.json`; la disponibilidad se calcula en `scripts/ending_rules.gd`. La selección se realiza en S18 sin enemigos y con la simulación pausada. Seleccionar una opción abre su coste y requiere confirmar antes de guardar el epílogo.

- **Archivo:** siempre disponible tras vencer Horizonte. Mantiene manifestaciones y continuidad resonante bajo el control del núcleo; limita autonomía.
- **Olvido:** siempre disponible tras vencer Horizonte. Apaga abruptamente, pierde archivos resonantes y extingue Veya y la continuidad resonante de Mara. No borra memoria biológica ni huellas ordinarias.
- **Transformación:** requiere exactamente los cuatro flags. Exporta información parcial y permite despedirse; extingue las manifestaciones y destruye la interfaz de Nero. Veya no resucita ni permanece como copia consciente. Nero conserva cuerpo y memoria biológica.

Se utilizan las tres composiciones ya preparadas; la ilustración y el texto se presentan juntos. Los requisitos no leen ayudas de dificultad. Esta etapa no implementa el menú de asistencia de E11; se comprueba que flags ajenos de asistencia o tono no cambien las reglas de final.

## Guardado, cierre y continuación

Se conserva la ruta de campaña heredada `user://campaign_e06_debug.json`, para continuar una partida existente. El nombre ya no habilita marcadores: los flags E06_DEBUG_* se eliminan al migrar y no conceden victorias, ensayo o finales.

`save_store.gd` acepta el formato antiguo de cinco campos y schema 1. La campaña nueva añade un campo `closure` y escribe schema 2, manteniendo checksum, temporal validado y copia anterior. `finale_progress.gd` migra una partida antigua válida y conserva primero una copia `campaign_e06_debug.json.schema1`; no la sobrescribe en cargas posteriores. Una recuperación antigua de S18 sin victoria real se traslada a S16.

`closure` contiene estado, elección, finales vistos e instantánea base previa de S16. La instantánea no contiene otra instantánea. La lista de finales vistos se conserva separada del progreso que se restaura, dentro de la misma transacción de guardado.

| Momento de cierre | Al volver a cargar |
|---|---|
| Antes de entrar en S17 | Checkpoint confirmado, sin victoria inventada |
| Después de guardar la entrada a S17 | S16 con recursos restaurados; se puede reintentar |
| Después de ganar Horizonte, antes de elegir | S18, decisión segura y núcleo intacto |
| Después de confirmar una opción, antes o durante el epílogo | Mismo epílogo y elección confirmada |
| Después de «Continuar / S16» | Instantánea previa de S16, Horizonte pendiente de repetir y finales vistos conservados |

Volver a preparar desde la decisión restaura esa misma instantánea. Los cambios posteriores a capturarla no se incorporan automáticamente a ella: preparar encargos antes del siguiente intento y entrar de nuevo en S17 actualiza la instantánea. No se promete conservar cambios posteriores a la instantánea al restaurarla.

Las escrituras fallidas conservan el estado anterior: no dan victoria, no confirman elección y no descartan la decisión. Un principal corrupto recupera la copia anterior válida; si ambos son inválidos, se bloquea la escritura y se conservan los archivos. Ejecutables antiguos de E08 no conocen schema 2; la copia `.schema1` permite una recuperación manual de la partida previa a migrar, no una sincronización automática con versiones antiguas.

## Cómo probar esta entrega

1. `entregas/Probar-E09-E10.cmd`: inicia una partida aislada nueva en S13, con H1/H3 preparadas y encargos opcionales pendientes. Lee N-0, activa/conecta el Eco del ensayo y pulsa F/Y en el puerto. Continúa a Mara.
2. Comprueba los avisos, transición, reintento y rendición de Mara. Habla con ella y recorre S15/S16. Abre el atajo para regresar a Veya, Lyra y Orun; consulta J para localizar lo pendiente.
3. Descansa en S16, entra en S17 y vence Horizonte. Comprueba que se abre una decisión segura y que Transformación está bloqueada si faltan encargos.
4. `entregas/Probar-Finales.cmd`: inicia otra partida aislada nueva en S16 con Mara, ensayo y los cuatro requisitos preparados como datos de revisión. Horizonte sigue pendiente de vencer. Permite revisar los tres finales sin repetir los sectores anteriores.
5. En la elección, lee y confirma cada coste. Tras un epílogo, usa S16 para repetir Horizonte y comprobar que se conservan los finales vistos. Cada acceso de revisión inicia un archivo aislado nuevo; no reanuda el ensayo anterior al volver a abrirlo.
6. `entregas/Ecos-E09-E10.exe` sin argumentos abre la campaña normal compatible o comienza en S01. Esta ruta permite revisar manualmente cerrar y volver a abrir una misma campaña. Las pruebas automatizadas de recuperación usan archivos aislados y no alteran la campaña normal.

Controles anteriores: A/D, salto Espacio, esquiva Mayúsculas, ataque/carga con ratón, Q curación, E/LT Eco/Ancla, F/Y interacción, G/↑ modo Ancla. J/↓ es el diario; F8 mantiene el modo de efectos reducidos. E11 cerrará menú general, mapa, reasignación, sonido y opciones persistentes.

## Verificación y próxima revisión

Comando: `./tools/verify_final.ps1 -Export -Render`. Importa, ejecuta la regresión, captura 17 vistas y exporta Windows. El ejecutable comprueba Mara, las dos fases de Horizonte, los tres epílogos, historial y vuelta a S16; también se arrancan ambos accesos de revisión.

Resultados concretos y límites de lo ejecutado: `docs/evidencias/E09_E10_INFORME.md`. Quedan pendientes una partida humana completa, ajuste de dificultad, revisión narrativa del equipo, mando físico y rendimiento objetivo. Esas revisiones no se presentan como realizadas por una prueba automatizada. No se inicia E11 por completar estas comprobaciones.
