# VIVO-V1 · Integración del trabajo del equipo

Encargo del usuario, 2026-12-09: incorporar prólogo y despertar al comenzar, conversaciones progresivas, fragmentos para comprar mejoras, presentación de enemigos y puertas, voces si es posible y profundidad de fondos. Autoriza este cambio de alcance después de E15; la economía antes pospuesta pasa a formar parte de esta integración. Resultado para revisión humana, versión 0.9.0-vivo. No se aprueban las revisiones finales pendientes de E15 en nombre del equipo.

## Qué se adapta del prototipo

Se conserva la idea de prólogo, el intercambio «RECUERDA» / «No puedo», el ritmo de conversación, la estación de Orun, las recompensas visibles y las capas de parallax. El código nuevo se adapta a la campaña V8 existente. No se trasladan el GameState en memoria, los fallos de registros, la puerta sin colisión, ni los controles del prototipo. El proyecto ecos-prueba-1 se conserva sin modificaciones.

Se mantienen las 18 salas, tres arquetipos comunes, accesos y requisitos de los tres finales. El alcance autorizado incluye ahora fragmentos y mejoras opcionales. No se introducen nuevas regiones, doble salto, reflejo, rebote aéreo, carreras o nuevas habilidades por aparecer en el prototipo.

## Primer comienzo y narrativa

Nueva partida conserva el procedimiento de confirmación/copia anterior. Antes de la transición escribe INTRO_PENDING en la campaña. Después reproduce un prólogo omisible con señal de cápsula original, terminal, persona desconocida, salto temporal, despertar y título. El cierre sitúa la campaña **dos años después del despertar**, coherente con S13 y el trabajo de Nero como recolector.

F/Y completa el texto o avanza; Esc/Menú omite. Ambas rutas guardan INTRO_DONE y limpian INTRO_PENDING antes de mostrar el objetivo inicial. Si se cierra antes de terminar, Continuar reanuda el prólogo pendiente. Una partida anterior sin estas banderas continúa normalmente sin un prólogo retroactivo. Una nueva campaña tiene su propio comienzo; la bandera no es una preferencia global del ordenador.

Las voces, subtítulos y texto progresivo siguen disponibles con efectos reducidos. La lectura requiere avance del jugador en los diálogos; no se descartan frases por un temporizador. En la intro hay cartelas con espera y omisión explícita. Si falla el guardado de finalización se permite reintentar y no se marca como completada.

## Conversaciones y voces

La caja de conversación identifica hablante, muestra texto progresivamente y divide las intervenciones largas en páginas cortas. La primera pulsación completa la página y la siguiente avanza; Esc cierra. Las variantes de Orun, Lyra y Veya usan el progreso existente; Mara tiene su conversación posterior a la victoria. No se reabre la conversación por la pulsación que la cierra.

La presentación compacta deja visibles a los personajes y oculta temporalmente el HUD. El botón Taller de Orun abre la compra sin convertirla en requisito narrativo. Los controles se consultan a través de las asignaciones actuales.

El usuario pide después una interfaz más pequeña y minimalista. Se sustituye la conversación con botones grandes por una tarjeta de 272×55 en el lienzo 320×180, con hasta tres líneas, avance por tecla/clic y enlace pequeño al taller (también Tab/Vista). La tarjeta ocupa aproximadamente el 26 % del lienzo, sin oscurecer el resto del mundo; los terminales se paginan igual. El objetivo inicial es breve. Diario, mapa, compra y decisiones siguen siendo pantallas que el jugador abre de forma explícita.

El HUD tiene barras de 54×2,5, números pequeños y fragmentos en una esquina. El objetivo se resume en una línea; el nombre de sala desaparece a los 3,5 segundos. No hay bandas grandes permanentes ni instrucciones de combate bajo la pantalla. El aviso de interacción aparece cerca de un objeto y los mensajes de bloqueo/recogida duran cinco segundos. Ancla muestra información contextual solo al conectarse o al intentar usarla. El diario y la pausa conservan instrucciones completas.

Se utiliza TTS nativo de Godot con voces españolas del sistema. No hay servicio de pago, clonación de voces ni paquetes nuevos. En este equipo Godot detectó Microsoft Sabina y Microsoft Raul y confirmó generación de voz durante la prueba. No se redistribuyen esas voces. En un equipo sin voces españolas se mantienen subtítulos y las opciones informan de su ausencia. Se pueden desactivar y tienen volumen independiente combinado con el volumen general. La alternancia de voces y tono es presentación sintética, no actuación o doblaje humano validado.

Referencia de implementación: [TTS Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/audio/text_to_speech.html) y [DisplayServer](https://docs.godotengine.org/en/4.7/classes/class_displayserver.html#class-displayserver-method-tts-speak). La biblioteca del sistema determina disponibilidad y timbre; no se promete idéntica voz en otro ordenador.

## Fragmentos y mejoras

Los ocho enemigos comunes del diseño actual tienen ID estable y un primer drop de dos o tres fragmentos. Hay seis depósitos opcionales de cuatro fragmentos en S02/S05/S07/S10/S13/S15. El máximo de esta edición es 45. El objeto brilla, se aproxima a Nero y se guarda al recogerlo. No se exige moneda para puertas, Ecos, misiones o finales. Los fragmentos no son Resonancia consumible de combate.

| Mejora | Efecto por nivel | Niveles | Costes |
|---|---|---:|---|
| Núcleo resonante | +15 Resonancia máxima | 2 | 5, 9 |
| Coraza de viaje | +10 PV máximos | 2 | 5, 9 |
| Filo resonante | +2 a los golpes normales y +3 al cargado | 2 | 5, 9 |

La estación se abre al hablar con Orun en S01 y seleccionar Taller. Comprar todas cuesta 42 fragmentos. Son valores iniciales para revisión de equilibrio, no una economía probada por jugadores. Se conserva la curación y la regeneración normal; las mejoras no añaden movimientos.

El libro mayor usa banderas FRAGMENT_ID y objetos SHOP_ID_NIVEL dentro del esquema 2 ya válido. El saldo se calcula a partir de fuentes y compras persistentes. Cada fuente se cobra una sola vez, aunque reaparezca un enemigo. El saldo y las compras se conservan al morir, cargar y regresar de un final; el snapshot de S16 no los revierte. Si falla la escritura no cambia el saldo/equipo y el objeto permanece. No se hace una migración destructiva de partidas anteriores.

IDs, cantidades ya distribuidas y costes de las compras existentes son históricos: no se deben cambiar para recalcular retroactivamente el saldo de una partida. Un rebalance futuro requiere nuevos IDs/versionado o una migración explícita. No se añaden saldos duplicados al mapa ni a los finales.

## Enemigos, puertas y fondos

Los fotogramas reales del Acechador, Guardián y Devorador se sincronizan con anticipación, ataque y recuperación de su IA. Hay poses distintas por arquetipo: preparación del salto, peso de la embestida y pulsación durante drenaje. La opción Movimiento reducido suprime los desplazamientos añadidos. No se cambian sus colisiones, daño base o ventanas de ataque para producir un efecto visual.

Se reutilizan arco y puertas existentes para hacer más visibles las salidas. Color y marco distinguen acceso permitido o bloqueado, leyendo los requisitos y atajos existentes. Cerca se muestra el destino. No se añaden colisiones decorativas ni se trasladan los fallos del prototipo.

Se copian byte a byte doce capas originales del equipo para Refugio, Galerías y Asteria. Manifiesto: resources/living/parallax_manifest.json. Las capas se dibujan con velocidades diferentes, comparten la escala de origen y mantienen sus alturas originales. No se fuerza repetición de bordes ni se crean colisiones a partir de fondos. Movimiento reducido desactiva el desplazamiento relativo. La arquitectura y el terreno siguen siendo parte del escenario estable.

El prólogo usa un WAV generado por tools/build_living_audio.py con biblioteca estándar. Su procedencia se añade al audio del proyecto. Las nuevas capas conservan la atribución/procedencia del paquete del equipo; sus permisos definitivos siguen siendo revisión del equipo.

## Cómo verificar y revisar

`./tools/verify_living.ps1 -Export -Render -Walkthrough` importa, ejecuta la regresión, audita el sello VIVO_V1, captura y exporta Ecos-Vivo.exe/PCK. Conserva los sellos e informes E12–E15. Las pruebas usan almacenamiento aislado; no borran partidas normales. El flag --living-smoke verifica las funciones nuevas dentro del ejecutable; --e14-perf se conserva como herramienta de benchmark y sus resultados se guardan con prefijo VIVO_V1.

Para jugar: entregas/Ecos-Vivo.exe y su PCK juntos. Continuar usa la partida compatible. Para ver la intro sin sustituir la campaña habitual, Probar-Vivo.cmd crea un perfil aislado nuevo en cada arranque; por eso vuelve a mostrar el prólogo cada vez. Para comprobar persistencia entre sesiones se usa el EXE normal con una partida de prueba y copia previa de datos.

Revisión humana: omitir/terminar prólogo, salir a mitad y continuar; escuchar voces y regular volumen; completar páginas con teclado/mando; recoger y gastar, morir y volver; comparar ataques y parallax con efectos reducidos; comprobar claridad de puertas; jugar la campaña sin compras y con mejoras. Las pruebas técnicas no certifican agrado, dificultad o calidad vocal. Ver el informe VIVO_V1_INFORME.md para resultados y límites exactos.
