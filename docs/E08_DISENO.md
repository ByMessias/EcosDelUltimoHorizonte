# E08 — tres enemigos y adaptación visual

Fecha: 2026-10-27. Versión: 0.4.0-e08. Implementación entregada para revisión humana; E09 no iniciada. La instrucción del usuario de continuar acepta E07 como base para esta etapa.

## Alcance y decisiones

La ficha E08 pide cerrar Acechador, Guardián y Devorador, conectar sus gráficos y probar combinaciones limitadas. La especificación V8 fija Acechador 30 PV/daño 10, Guardián 60 PV y defensa frontal vulnerable a H1 o flanqueo, y Devorador 40 PV, drenaje 15 y golpe 8. Se mantienen esos valores y las mecánicas anteriores. Centinela continúa como minijefe existente, fuera del catálogo de tres enemigos comunes.

Decisiones de implementación ajustables: interpretar «drenaje 15» como 15 RES/s; canalización máxima 1,4 s; alcance 110 px; avisos de 0,65/0,70 s y un máximo de dos enemigos en un encuentro mixto. Son parámetros iniciales para revisión y ajuste, no cifras adicionales impuestas por la referencia extensa.

## Guardián

60 PV, cuerpo de 22 × 28 y presentación de 28 px de altura. Aproxima lentamente a Nero, anuncia la estocada durante 0,65 s, ataca durante 0,16 s y se recupera 0,9 s. Daño 10. La dirección se fija al comenzar el aviso; no se gira para corregir el ataque después de que Nero lo rodee. Comprueba rango, altura, orientación y pared en el impacto. Evita caminar al vacío mediante una consulta de suelo delante.

El frontal protegido se determina por la posición real del atacante respecto a su orientación, no por el nombre de una animación. Golpes frontales bloqueados no reducen vida ni recuperan Resonancia. La espalda recibe daño normal aunque el escudo siga entero. Un cargado con H1 rompe la defensa de esa instancia, aplica el daño cargado existente e interrumpe. A partir de ahí acepta ataques frontales básicos. Un cargado sin H1 no rompe el frontal. La defensa vuelve al reaparecer el enemigo común, como su vida.

El escudo se dibuja del lado protegido y desaparece al romperlo. El destello indica bloqueo; la barra cambia de dorado a cian cuando pierde defensa. El efecto de estocada representa su alcance durante la ventana activa. La animación lee los estados de la IA y no decide el daño.

## Devorador

40 PV, cuerpo 22 × 24 y depósito que diferencia su silueta del Acechador. Desde distancia anuncia y canaliza un vínculo; cerca elige un golpe de daño 8. La elección de ataque se hace antes del aviso y no cambia a otro tipo de golpe a mitad de la ejecución.

El vínculo consume 15 RES/s durante como máximo 1,4 s: hasta 21 RES por canalización antes de los demás sistemas de recuperación. Tiene alcance 110 y comprueba visibilidad en cada paso activo. No drena por paredes, por debajo de cero o sobre un actor muerto; el drenaje no añade daño de salud. Alejarse, cortar visibilidad, esquivar o un golpe físico válido interrumpen y llevan a recuperación de 1 s. El cargado también interrumpe. No necesita un recurso nuevo ni entrega moneda.

Color coral con partículas hacia el enemigo para la transferencia hostil; Ancla conserva su cian. El aviso previo es más tenue y muestra anticipación. El cuerpo a cuerpo usa su propia ventana de impacto único y no drena recursos simultáneamente.

## Distribución

| Sala | Encuentro |
|---|---|
| S03 y demás posiciones previas | Acechadores existentes, sin modificar su IA |
| S08 Mercado | Un Guardián, después del cruce alimentado; reemplaza el marcador de depuración y al Acechador provisional de esa sala |
| S09 Regulador | Un Devorador antes de la obtención de H3 |
| S10 Puente | Un Devorador junto al recorrido de Ecos y consola |
| S11 Testimonio | Un Guardián y un Devorador en el ramal opcional |
| S07/S12 | Checkpoints sin nuevos encuentros hostiles |

No se añadieron regiones, salas, tres enemigos adicionales de los conceptos, combate de Mara/Horizonte ni finales. Las plataformas obligatorias siguen alimentadas. Un vínculo puede dejar RES en cero, pero no elimina esas plataformas ni impide sostenerlas con Ancla gratuita. El combate físico y H1 tampoco dependen de esa energía.

## Integración técnica y visual

EncounterEnemy comparte movimiento, visibilidad, recepción de daño y ventanas. Guardian/Devorador eligen sus reglas. Los parámetros editables están en guardian_settings.tres y devorador_settings.tres; salud, defensa y ataque activo son estado de cada instancia. No se duplica progreso de campaña en el arte.

Nero transmite el atacante a receive_attack cuando un enemigo lo admite; el resto de objetivos conserva receive_hit. Así la defensa conoce el lado de llegada sin alterar el alcance, daño, combo o recompensa por acción de Nero. Los ataques bloqueados devuelven false y no conceden los 8 RES de un golpe válido.

Los atlas normalizados del equipo, escudo y depósito de ARTE-V02 se reutilizan. Se conectaron las filas de movimiento, aviso/ataque, recuperación, daño y muerte; las poses de daño tienen prioridad sobre el estado de recuperación para no perder la reacción. Los residuos de muerte siguen sin colisión y conservan sus piezas de silueta durante el desvanecimiento.

La variante sector03.json reúne la campaña E08; el nombre es una variante técnica, no una región nueva. Conserva las 18 salas y el guardado schema 1 existente (campaign_e06_debug.json, nombre heredado por compatibilidad). Los enemigos comunes reaparecen al regresar/cargar; no conceden flags de jefes, objetos o moneda. Sus IDs de encuentro son estables para inspección, pero sus muertes comunes no se guardan como hitos.

## Cómo probar

Abrir entregas/Probar-E08.cmd: empieza en el lado seguro de S08 con H1/H3 preparadas y partida aislada. No reemplaza la campaña habitual. Ecos-E08.exe sin argumentos continúa la campaña normal. La escena e08_review.tscn ofrece la misma revisión para F6/MCP.

1. Cruzar el Eco del Mercado y golpear al Guardián por el frente: su vida y tu Resonancia deben permanecer iguales por ese impacto bloqueado.
2. Rodearlo durante el aviso y atacar la espalda. Probar también mantener clic/X 0,6 s y liberar con H1: el escudo debe desaparecer y aceptar golpes básicos frontales.
3. En S09 observar el vínculo coral del Devorador. Interrumpirlo con un golpe básico, esquivar o salir del alcance. Acercarse y distinguir el aviso de su golpe cercano de daño 8.
4. En S10 probar el recorrido y Ancla con poca Resonancia: los terminales alimentados siguen funcionando. El drenaje no convierte RES cero en daño de vida.
5. En S11 revisar la combinación de dos enemigos. Hacer una pausa, recibir daño, morir o regresar al checkpoint y comprobar el reinicio de los enemigos comunes.

Las pruebas de pared añaden un muro solo en el entorno aislado de QA; no se añadió ese obstáculo a la geometría de la campaña. Balance, comodidad con mando físico, recorrido humano completo y pulido visual siguen requiriendo revisión humana.
