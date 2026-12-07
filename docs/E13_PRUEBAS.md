# E13 · Prueba y corrección de la alfa

Versión candidata: **0.7.1-qa**. E12 aceptada operativamente por el usuario al encargar la siguiente etapa. E13 está en curso; E14 no iniciada. Se conserva el alcance de 18 salas y tres arquetipos. El banco resonante está propuesto y pospuesto por decisión del usuario, no implementado.

## Comentarios recibidos y tratamiento

Fuente: comentario del usuario en este chat, durante E13. No se atribuyen pruebas a la amiga ni a otras personas sin confirmación. La versión exacta que jugó no fue indicada; el contexto es la alfa compartida 0.7.0.

| Observación | Resultado de esta iteración | Revisión pendiente |
|---|---|---|
| No se puede entrar de S12 a S13 | Reproducido: el puerto queda fuera del alcance vertical al estar sobre su Eco. Se amplía el alcance de ese mecanismo y del ensayo de S13; se mantiene la conexión real de Ancla. | Repetir desde la partida del usuario |
| Falta orientación y propósito | Nueva presentación de Nero al empezar una campaña y objetivo visible que cambia con Ruptura, Ancla, puerto, ensayo y jefes. | Confirmar comprensión sin instrucciones externas |
| Se puede pasar saltando todos los enemigos | El Mercado exige resolver su encuentro para abrir la salida; el Testimonio exige resolver el suyo para recoger la recompensa. Su resolución queda guardada. | Dificultad y ritmo del primer recorrido |
| Escenarios con pocos obstáculos | Se añaden obstáculos bajos en Mercado y Testimonio, dentro de las salas actuales. | Lectura y comodidad del combate |
| Movimiento normal demasiado rápido | Campaña activa a 150 px/s, antes 180; salto, gravedad y esquiva conservan sus valores. | Sensación de control y ritmo |
| Mejoras y recursos que motiven explorar | Propuesta concreta en PROPUESTA_BANCO_RESONANTE.md; el usuario eligió probar primero estos ajustes. | Decisión de alcance en otra iteración |

Los enemigos actuales son Acechador, Guardián y Devorador. Esta iteración cambia la función de dos encuentros; no añade un catálogo nuevo de enemigos. Los tres jefes y sus valores de vida permanecen. Se conservan las mejoras existentes de vida y acceso y los requisitos narrativos de los finales.

## Correcciones adicionales detectadas por Codex

- C cargaba el checkpoint y podía asignarse además a salto. Ahora la carga forma parte de las acciones reasignables y de la detección de conflictos. Para usar C en otra acción primero se cambia la tecla de carga. Los perfiles anteriores con duplicados se recuperan en memoria con aviso; el original no se sobrescribe por leerlo.
- Mapa y diario podían volver a abrirse en la misma pulsación de cierre. Se procesan mediante eventos no consumidos por la interfaz. Se aplica la misma solución a interacción y carga para que F cierre conversaciones sin abrirlas inmediatamente otra vez.
- El texto de la puerta ocultaba el motivo del bloqueo. Ahora el aviso permanece visible cinco segundos y se limpia al resolverlo o cambiar de sala.

## Compatibilidad

Se conserva el esquema de guardado y sus identificadores. Los puertos siguen exigiendo H3 y Ancla válida; no se añade un atajo que omita la historia. El alcance especial es 28 px horizontales y 52 verticales solamente en los dos mecanismos afectados. Las otras interacciones conservan su distancia.

Los encuentros usan flags S08_ENCOUNTER_CLEARED y S11_ENCOUNTER_CLEARED. Las partidas que ya poseen H3 conservan el paso por el Mercado; quienes ya recogieron el Testimonio conservan su recompensa. Los enemigos comunes pueden reaparecer al volver, pero la resolución registrada no se exige de nuevo. Se preserva la retirada por la entrada de cada sala.

La velocidad de campaña se configura en `resources/campaign_movement.tres`, aplicada a una copia local del personaje. Las escenas históricas de pruebas mantienen su perfil original. El recorrido completo de la campaña activa se verifica explícitamente a 150 px/s, incluidos saltos y Ecos alimentados.

El sello de E12 se conserva como referencia. Las correcciones se inventarían por separado con `tools/audit_alpha.py --stage E13 --freeze`; la verificación usa `--check --stage E13`. No se presenta un cambio al sello original como ausencia de cambios.

## Prueba del jugador

Usar la versión 0.7.1. Para repetir el puerto con la partida anterior, abrir el ejecutable normal y Continuar. Para revisar el comienzo desde cero sin reemplazarla, usar `Probar-E13.cmd`; ese lanzador crea un perfil nuevo en cada ejecución.

1. Sin consultar una guía, comenzar, leer la presentación y explicar con tus palabras qué intentas conseguir y hacia dónde irías. Comprobar si el objetivo visible ayuda sin distraer.
2. Recorrer Canal y Taller con la nueva velocidad. Anotar un salto o una situación que se sienta demasiado lenta, rápida o imprecisa.
3. Llegar al Mercado. Intentar salir antes y después del encuentro; regresar y comprobar que la resolución se conserva. Repetir con la recompensa del Testimonio.
4. En S12, mantener E/LT sobre el Eco alimentado, acercarse al puerto y pulsar F/Y. Probar tanto en el suelo como sobre el Eco. Entrar por la puerta derecha a S13. Si falta un paso, leer el aviso en pantalla.
5. Abrir y cerrar mapa y diario con la misma tecla. Hablar y continuar con F. Reasignar la carga de checkpoint antes de intentar usar C para otra acción.
6. Cerrar y Continuar desde el ejecutable normal; confirmar que el estado esperado, objetos y encargos permanecen. El lanzador aislado no es una prueba de persistencia entre sesiones porque crea otro perfil.
7. Anotar si los avisos de ataques y el audio ayudan a anticipar lo que ocurre. Registrar el dispositivo usado; una prueba de teclado no cuenta como mando físico.

Para comprender el inicio, realizar el primer paso antes de recibir explicaciones. Los demás son casos dirigidos de regresión y no se confunden con una observación independiente. No se necesita grabación; si se registra vídeo de otra persona se obtiene antes su consentimiento.

Formulario breve: E13_FORMULARIO.txt. Se sugieren entre tres y cinco participantes nuevos si están disponibles. Si se intercambian pruebas dentro del equipo, registrar esa menor independencia. No se inventan participantes ni tiempos de partida.

## Estado y siguiente revisión

Las comprobaciones técnicas y el recorrido están en `docs/evidencias/E13_INFORME.md`. Queda repetir la entrada S12→S13 con el usuario, valorar orientación, velocidad y dificultad, y recibir observaciones de otros jugadores. E13 no se declara cerrada ni se inicia E14 solo porque las pruebas automáticas pasen.
