# Especificación de la edición de ocho semanas

Estado: aceptado por el usuario al encargar E01 el 2026-10-24. Esta especificación sustituye las cantidades, adquisiciones y sistemas del GDD extenso solo para este ciclo. Conserva sus reglas de identidad, memoria y consecuencias de los finales salvo las simplificaciones explícitas de aquí.

Revisión documental E00 del 2026-10-24: propuesta conservada, sin aprobación humana ni cambios de cantidades. Decisiones, tareas y una ambigüedad narrativa pendiente se registran en [E00_REVISION.md](E00_REVISION.md). Las versiones de herramientas siguen siendo candidatas pendientes de comprobación en E01.

## Producto

Ampliación autorizada 2026-12-09 (VIVO-V1): el usuario solicita incorporar prólogo/despertar, conversaciones progresivas, fragmentos para mejoras, voces opcionales, presentación de enemigos/puertas y parallax. Sustituye la decisión anterior de posponer el banco únicamente en lo descrito en [VIVO_V1_INTEGRACION.md](VIVO_V1_INTEGRACION.md): tres mejoras opcionales, dos niveles, sin puertas o finales de pago. Las exclusiones de movimientos/regiones se mantienen. Los apartados originales siguientes son la base histórica; las cantidades y reglas ampliadas se consultan en esa guía y sus recursos de datos.

Juego individual para Windows de 64 bits, de 18 salas y 3 sectores. Duración objetivo de primera partida: 60 a 90 minutos, ajustable tras observar jugadores. Teclado y mando, una campaña guardada, idioma español. Objetivo de presentación: pixel art sencillo y consistente, sin pretender reproducir en sprites de 32 píxeles toda la textura de las ilustraciones conceptuales.

Motor candidato Godot 4.7.2 estándar, GDScript y Compatibility. E01 debe fijar versiones definitivas después de comprobar la cadena de herramientas. Diseño base 320 × 180 con escalado entero y controles legibles; los menús pueden utilizar una capa de mayor resolución si la lectura lo exige y se documenta.

## Sistemas incluidos

Nero: movimiento lateral, salto variable, esquiva terrestre, combo de dos golpes, cargado, interacción y curación. No hay agarre de borde, salto de pared, ataque aéreo descendente especial o dash aéreo. Se permite ataque básico en aire, con el mismo alcance y sin rebote.

Valores iniciales: velocidad 180 px/s; gravedad 1.200 px/s²; impulso 390 px/s; margen tras borde 0,10 s; memoria de salto 0,12 s. Esquiva 0,30 s con 0,10 s inicial de invulnerabilidad y 0,55 s de recarga. Son parámetros de prueba.

Vida 100; Resonancia 100. Golpes 10 y 15; cargado 25 tras 0,6 s. Impacto enemigo básico 10; peligro de escenario 10. Invulnerabilidad tras daño 0,8 s. Curar recupera 30 y cuesta 40 tras canalizar 0,9 s; interrumpir no cobra. Ataque físico válido recupera 8 de energía por acción, no por cada objetivo golpeado. Fuera de combate, tras cuatro segundos, regenerar 3/s hasta 30. Checkpoints restauran las barras.

No hay moneda ni tienda. Dos mejoras opcionales de +20 de vida en S05 y S11 elevan el máximo a 140, sin condicionar el acceso a los finales. La Resonancia máxima no se mejora. Objetos narrativos y mejoras son únicos y persistentes.

## Controles mínimos

A/D o palanca: movimiento. Espacio/A: salto. Mayúsculas/B: esquiva. Botón izquierdo/X: ataque y mantener para cargar. E/gatillo izquierdo: Eco y mantener para Ancla. F/Y: interacción. Q/botón superior derecho: curación. Tab/Vista: mapa. Escape/Menú: pausa. Permitir reasignar y alternar Ancla mediante pulsación, sin exigir mantener.

## Ecos y acceso

Pulso inicial: objetivo visible hasta 80 píxeles; activación de 5 s, aviso de 1 s antes de extinguirse. Terminal obligatorio alimentado: coste cero. Activación personal opcional: coste 10. Máximo tres objetos personales simultáneos; interfaz anticipa cuál se sustituye. No se cobra si el volumen de aparición está ocupado.

Ancla H3 se obtiene en S09. Extiende hasta 5 s adicionales; un anclaje a la vez. Coste personal 5/s; terminales obligatorios alimentados sin coste personal. Se rompe al salir de sala, recibir daño o alejarse más de 160 píxeles, con salida de 0,5 s. No se introducen Eco Inverso, Forma Resonante ni simulación de tiempo reversible.

Ruptura H1 se obtiene tras Centinela en S04. Añade al cargado la capacidad de romper barreras señaladas y el blindaje frontal del Guardián. El cargado previo solo interrumpe. Las barreras rotas permanecen abiertas.

El núcleo despierta por tres hitos concretos: regulador en S04, nodo del barrio en S09 y puerto N-0 en S13. Se reemplaza así la distribución regional del GDD largo. Los pulsos repetidos del jugador no incrementan un contador moral oculto.

## Mapa y checkpoints

Ruta principal: S01 → S02 → S03 → S04 → S06 → S07 → S08 → S09 → S10 → S12 → S13 → S14 → S15 → S16 → S17 → S18. S05 es ramal de S03 después de H1; S11 es ramal de S10. Las flechas permiten retorno salvo bloqueo de una arena activa. El tercer final requiere visitar esos dos ramales y realizar los encargos.

| Sala | Función | Persistencia o requisito |
|---|---|---|
| S01 Refugio | Inicio, Orun y Lyra; checkpoint | Conversaciones de encargos |
| S02 Canal | Enseñanza segura de Eco | Primer archivo |
| S03 Taller abandonado | Primer Acechador y preparación | Acceso a ramal S05 |
| S04 Centinela | Minijefe; H1; primer nodo | Jefe no reaparece |
| S05 Registro cerrado | Ramal con H1; prueba de Orun y mejora | Objetos únicos |
| S06 Compuerta | Checkpoint; salida con H1 | Atajo a S01 |
| S07 Barrio de Veya | Veya y checkpoint | Encargo y grabación |
| S08 Mercado | Plataformas y Guardián | Segundo lenguaje visual |
| S09 Regulador | Desafío sencillo; H3; segundo nodo | Mejora sin jefe adicional |
| S10 Puente | Práctica de Ancla; encargo de Lyra | Puente físico permanente |
| S11 Testimonio | Ramal; muerte de Veya y mejora | Prueba narrativa única |
| S12 Estación | Checkpoint y acceso a Asteria con H3 | Atajo a S06 |
| S13 Laboratorio | Origen N-0 y ensayo de descarga | Tercer hito de sincronización |
| S14 Mara | Jefe de dos fases | Autorización del cierre |
| S15 Archivo final | Recapitulación y tareas pendientes | Nunca bloquea regresar |
| S16 Antesala | Checkpoint | Atajo a S12 |
| S17 Horizonte | Jefe de dos fases | Defensas desactivadas |
| S18 Cierre | Elección segura y checkpoint de recuperación técnica | Epílogos; continuación vuelve a S16 |

Los seis checkpoints están en S01, S06, S07, S12, S16 y S18. S18 registra una recuperación técnica de la decisión si se cierra el programa después de ganar, pero no permite saltar al jefe desde una partida sin victoria. Tras ver un final, «Continuar» restaura explícitamente la instantánea previa de S16, con todos los progresos previos, para repetir desenlaces. El estado de finales vistos se conserva aparte.

No hay viaje rápido: los tres atajos permiten regresar sin atravesar toda la campaña. Los CP S01/S07 también alojan personajes, evitando escenas de reunión o teletransporte no definidas.

## Enemigos y jefes

Acechador: 30 de vida, agacharse 0,45 s antes del salto, daño 10. Guardián: 60 de vida, estocada anunciada y blindaje frontal; rodearlo o usar H1. Devorador: 40 de vida, vínculo visible de drenaje 15 con alcance limitado y golpe de 8; interrumpir o alejarse. Ninguno proporciona moneda.

Centinela: 140 de vida, barrido frontal y recuperación; plataforma opcional facilita rodearlo. Entrega H1, cambiando expresamente su recompensa respecto al GDD extenso.

Mara: vida inicial 500, dos fases; sondas y campo de supresión en fase 1, secuencias más largas con pausa mayor en fase 2. Siempre existe suelo físico seguro. No requiere Reflejo, Eco Inverso ni técnicas pospuestas. Victoria no implica su muerte.

Horizonte: vida inicial 700, dos fases; repite patrones conocidos y alterna plataformas alimentadas. La última fase combina dos amenazas legibles, sin exigir Forma Resonante. Derrota desactiva defensas; no destruye el núcleo antes de elegir.

Cada jefe tiene un punto de reintento próximo, arena determinista, señal de cambio y dos o tres patrones como máximo por fase. B ajusta duraciones con jugadores; Codex no equilibra aumentando vida de forma automática.

## Narrativa y condiciones de final

Se conserva el despertar dos años antes de la campaña, el oficio posterior de Nero, la longevidad de Orun por suspensión y la existencia consciente de Veya mantenida por su ancla. La revelación sobre memoria vacía y firma no indexable se entrega en S13. Torres y Mar de Cristal no son regiones jugables de esta versión; sus ideas se integran en archivos y geometría del barrio y laboratorio.

Encargos compactos: Orun recibe el registro S05 y se conversa con él en S01; Lyra recibe confirmación del puente permanente S10 en S01; Veya recibe el testimonio S11 y graba su relato en S07. Los pasos admiten recoger antes de aceptar. El ensayo S13 es obligatorio para conocer el coste, pero no completa por sí solo Transformación.

Flags: ORUN_LISTO, LYRA_LISTA, VEYA_LISTA y DESCARGA_PROBADA. Transformación requiere los cuatro. Archivo y Olvido no los requieren. No se bloquea un final por asistencia de dificultad o por una respuesta de tono.

Archivo restaura manifestaciones bajo el control del núcleo y limita autonomía. Olvido apaga abruptamente, pierde archivos resonantes y extingue a Veya y la continuidad de Mara. Transformación exporta información parcial, extingue manifestaciones con despedida y destruye la interfaz de Nero; no resucita a Veya ni conserva una copia consciente. Nero conserva memoria biológica. Los epílogos usan una composición por final y texto breve revisado.

## Guardado e interfaz

Una ranura de campaña y una copia anterior recuperable. «Nueva partida» pide confirmar antes de reemplazar una campaña existente. Guardado versionado, escritura temporal y reemplazo validado. IDs de objetos, puertas y misiones no dependen del nombre visible.

Guardar al descansar, recoger objeto único, abrir atajo, terminar conversación con consecuencia y vencer jefe. Cargar reaparece en checkpoint, con recursos completos y progreso confirmado. Morir no elimina objetos; enemigos comunes reaparecen y jefes vencidos permanecen vencidos. Las pruebas escriben en una ubicación aislada.

Menú, pausa, HUD, mapa de habitaciones visitadas, diario de cuatro requisitos, volumen, subtítulos, reasignación, reducción de destellos y asistencia de daño al 50 %. El jugador entiende dónde continuar sin leer el GDD. Diálogos y pausa detienen temporizadores.

## Contenido artístico y sonoro limitado

Un conjunto de Nero, tres enemigos, Centinela reutilizando piezas del Guardián, Mara y un núcleo modular para Horizonte. Tres familias de escenarios, no dieciocho tilesets. Retratos sencillos de personajes y tres composiciones de epílogo; reutilizar fondos con cambios significativos cuando sea apropiado.

Nero necesita reposo, carrera, salto/caída, dos golpes, carga, esquiva, daño, muerte, pulso y curación. Cada enemigo necesita reposo/desplazamiento, anticipación, ataque, recuperación, daño y muerte, permitiendo efectos para daño y desaparición. Alinear pies y pivotes; no aceptar fotogramas que cambien de tamaño accidentalmente.

Objetivo de audio: tres ambientes, tres bucles musicales y dos variaciones de combate, con efectos reutilizables. Preferir recursos propios o con licencia clara. Registrar autor, enlace, licencia y cambios; no suponer que un recurso encontrado en internet es reutilizable.

## Criterio de completo

Las 18 salas y tres finales se pueden recorrer en la versión exportada; no hay errores críticos conocidos, pérdida de partidas o bloqueos de progreso; los controles y ajustes funcionan; arte y audio comprometidos están presentes; fuentes y licencias permiten reconstruir y distribuir; el equipo registra una revisión final conjunta. La duración y el rendimiento se informan como medidas, no como promesas del diseño.



## Ajustes E13 solicitados por el usuario — 2026-12-06

La campaña activa usa velocidad normal de 150 px/s en campaign_movement.tres; los valores iniciales anteriores permanecen como referencia histórica. Se añaden orientación visible e introducción de propósito, alcance vertical de interacción en los puertos de S12/S13 y dos obstáculos bajos en S08/S11. El encuentro de Mercado abre su salida; el de Testimonio habilita su recompensa; ambas resoluciones se conservan y admiten partidas anteriores. No se amplían las 18 salas ni los tres arquetipos. El usuario propone una mesa de mejoras y elige probar primero estos ajustes: la propuesta no está implementada y la exclusión de moneda/tiendas permanece hasta una decisión posterior de alcance.
